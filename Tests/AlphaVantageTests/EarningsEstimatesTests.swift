//
//  EarningsEstimatesTests.swift
//
//  EARNINGS_ESTIMATES request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=EARNINGS_ESTIMATES&symbol=IBM&apikey=demo (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct EarningsEstimatesTests {
  private func decodeFixture() throws -> EarningsEstimates {
    let data = try Bundle.module.mockData(forResource: "EarningsEstimatesIBM", withExtension: "json", subdirectory: "TestData")
    return try EarningsEstimatesRequest(symbol: "IBM").responseDataTransformer(data)
  }

  /// The fixture's first estimate as sent, for editing one field at a time.
  private func firstEstimateFields() throws -> [String: String?] {
    let data = try Bundle.module.mockData(forResource: "EarningsEstimatesIBM", withExtension: "json", subdirectory: "TestData")
    let object = try JSONDecoder().decode([String: [[String: String?]]].self, from: data.replacingSymbol())
    return try #require(object["estimates"]?.first)
  }

  private func decode(_ fields: [String: String?]) throws -> EarningsEstimate {
    try JSONDecoder().decode(EarningsEstimate.self, from: JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: EarningsEstimatesRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "EARNINGS_ESTIMATES"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesFirstEstimate() throws {
    let estimates = try decodeFixture()
    #expect(estimates.symbol == "IBM")
    #expect(estimates.estimates.count == 42)
    #expect(estimates.estimates.filter { $0.horizon == .fiscalYear }.count == 2)
    #expect(try estimates.estimates.first == EarningsEstimate(
      date: #require(MarketDay("2027-12-31")), horizon: .fiscalYear,
      epsAverage: Decimal(string: "13.2588"), epsHigh: Decimal(string: "13.8995"), epsLow: Decimal(string: "12.3018"),
      epsAnalystCount: 25,
      epsAverage7DaysAgo: Decimal(string: "13.2431"), epsAverage30DaysAgo: Decimal(string: "13.2386"),
      epsAverage60DaysAgo: Decimal(string: "13.1501"), epsAverage90DaysAgo: Decimal(string: "13.1624"),
      epsRevisionsUpLast7Days: 1, epsRevisionsDownLast7Days: nil, epsRevisionsUpLast30Days: 17, epsRevisionsDownLast30Days: 5,
      revenueAverage: Decimal(string: "73257159400"), revenueHigh: Decimal(string: "74742362280"),
      revenueLow: Decimal(string: "71325270790"), revenueAnalystCount: 24
    ))
  }

  @Test func nullValuesAreNil() throws {
    let oldest = try #require(decodeFixture().estimates.last)
    #expect(oldest.date == MarketDay("2017-06-30"))
    #expect(oldest.horizon == .fiscalQuarter)
    #expect(oldest.epsRevisionsDownLast7Days == 0)
    #expect(oldest.epsRevisionsDownLast30Days == nil)
  }

  @Test(arguments: [("eps_estimate_analyst_count", "25.5000"), ("eps_estimate_analyst_count", "-1.0000"),
                    ("eps_estimate_revision_up_trailing_7_days", "one"), ("eps_estimate_average", "13.25x"),
                    ("horizon", "fiscal half"), ("date", "2027-13-31")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = try firstEstimateFields()
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test func roundTrips() throws {
    let estimates = try decodeFixture()
    #expect(try JSONDecoder().decode(EarningsEstimates.self, from: JSONEncoder().encode(estimates)) == estimates)
  }

  @Test func clientFetchesEarningsEstimates() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "EarningsEstimatesIBM", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let estimates = try await AlphaVantage.mocked(testIdentifier: identifier).earningsEstimates(symbol: "IBM")
    #expect(estimates.estimates.count == 42)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "EARNINGS_ESTIMATES")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
  }
}

private extension Data {
  /// Drops the top-level `symbol` so the body decodes as `[String: [[String: String?]]]`.
  func replacingSymbol() throws -> Data {
    var object = try JSONSerialization.jsonObject(with: self) as? [String: Any] ?? [:]
    object["symbol"] = nil
    return try JSONSerialization.data(withJSONObject: object)
  }
}
