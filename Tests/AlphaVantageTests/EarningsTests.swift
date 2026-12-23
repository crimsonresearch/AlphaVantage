//
//  EarningsTests.swift
//
//  EARNINGS request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=EARNINGS&symbol=IBM&apikey=demo (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct EarningsTests {
  private static let quarter: [String: String?] = [
    "fiscalDateEnding": "2026-09-30", "reportedDate": "2026-10-21", "reportedEPS": "2.95", "estimatedEPS": "2.88",
    "surprise": "0.07", "surprisePercentage": "2.4306", "reportTime": "post-market",
  ]

  private func decodeFixture() throws -> Earnings {
    let data = try Bundle.module.mockData(forResource: "EarningsIBM", withExtension: "json", subdirectory: "TestData")
    return try EarningsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  private func decodeQuarter(_ fields: [String: String?]) throws -> QuarterlyEarnings {
    try JSONDecoder().decode(QuarterlyEarnings.self, from: JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: EarningsRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "EARNINGS"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesAnnualEarnings() throws {
    let earnings = try decodeFixture()
    #expect(earnings.symbol == "IBM")
    #expect(earnings.annualEarnings.count == 31)
    #expect(try earnings.annualEarnings.first == AnnualEarnings(fiscalDateEnding: #require(MarketDay("2026-09-30")), reportedEPS: Decimal(string: "7.79")))
    #expect(try earnings.annualEarnings.last == AnnualEarnings(fiscalDateEnding: #require(MarketDay("1996-12-31")), reportedEPS: Decimal(string: "2.77")))
  }

  @Test func decodesQuarterlyEarnings() throws {
    let earnings = try decodeFixture()
    #expect(earnings.quarterlyEarnings.count == 123)
    #expect(try earnings.quarterlyEarnings.first == QuarterlyEarnings(
      fiscalDateEnding: #require(MarketDay("2026-09-30")), reportedDate: MarketDay("2026-10-21"), reportedEPS: Decimal(string: "2.95"),
      estimatedEPS: Decimal(string: "2.88"), surprise: Decimal(string: "0.07"), surprisePercentage: 2.4306, reportTime: .postMarket
    ))
    let preMarket = try #require(earnings.quarterlyEarnings.first { $0.reportTime == .preMarket })
    #expect(preMarket.fiscalDateEnding == MarketDay("2014-09-30"))
    #expect(preMarket.surprise == Decimal(string: "-0.78"))
    #expect(preMarket.surprisePercentage == -18.0556)
  }

  @Test(arguments: ["reportedDate", "reportedEPS", "estimatedEPS", "surprise", "surprisePercentage", "reportTime"],
        ["None", "", nil] as [String?])
  func unavailableQuarterValuesAreNil(field: String, value: String?) throws {
    var fields = Self.quarter
    fields[field] = .some(value)
    let quarter = try decodeQuarter(fields)
    #expect((quarter.reportedDate == nil) == (field == "reportedDate"))
    #expect((quarter.reportedEPS == nil) == (field == "reportedEPS"))
    #expect((quarter.estimatedEPS == nil) == (field == "estimatedEPS"))
    #expect((quarter.surprise == nil) == (field == "surprise"))
    #expect((quarter.surprisePercentage == nil) == (field == "surprisePercentage"))
    #expect((quarter.reportTime == nil) == (field == "reportTime"))
  }

  @Test(arguments: [("reportedEPS", "2.95USD"), ("surprisePercentage", "2.43%"), ("reportTime", "during-market"),
                    ("reportedDate", "10/21/2026"), ("fiscalDateEnding", "None")])
  func malformedQuarterValuesFailDecoding(field: String, value: String) {
    var fields = Self.quarter
    fields[field] = value
    #expect(throws: DecodingError.self) { try decodeQuarter(fields) }
  }

  @Test func roundTripsInAlphaVantageShape() throws {
    let earnings = try decodeFixture()
    #expect(try JSONDecoder().decode(Earnings.self, from: JSONEncoder().encode(earnings)) == earnings)
    let encoded = try JSONEncoder().encode(#require(earnings.quarterlyEarnings.first))
    #expect(try JSONDecoder().decode([String: String].self, from: encoded) == Self.quarter.compactMapValues { $0 })
  }

  @Test func clientFetchesEarnings() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "EarningsIBM", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let earnings = try await AlphaVantage.mocked(testIdentifier: identifier).earnings(symbol: "IBM")
    #expect(earnings.quarterlyEarnings.count == 123)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "EARNINGS")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
  }
}
