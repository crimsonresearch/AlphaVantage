//
//  ETFProfileTests.swift
//
//  ETF_PROFILE request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=ETF_PROFILE&symbol=QQQ&apikey=demo (fetched 2026-12-18), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct ETFProfileTests {
  private static let metrics = ["net_assets", "net_expense_ratio", "portfolio_turnover", "dividend_yield", "inception_date",
                                "last_updated", "leveraged"]

  private func fixtureData() throws -> Data {
    try Bundle.module.mockData(forResource: "ETFProfileQQQ", withExtension: "json", subdirectory: "TestData")
  }

  private func decode(_ data: Data) throws -> ETFProfile {
    try ETFProfileRequest(symbol: "QQQ").responseDataTransformer(data)
  }

  /// Decodes the fixture with top-level fields replaced, or removed for `nil`.
  private func decode(replacing changes: [String: Any?]) throws -> ETFProfile {
    var object = try #require(JSONSerialization.jsonObject(with: fixtureData()) as? [String: Any])
    for (key, value) in changes {
      object[key] = value
    }
    return try decode(JSONSerialization.data(withJSONObject: object))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: ETFProfileRequest(symbol: "QQQ").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "ETF_PROFILE"), URLQueryItem(name: "symbol", value: "QQQ")])
  }

  @Test func decodesMetrics() throws {
    let profile = try decode(fixtureData())
    #expect(profile.netAssets == Decimal(462400000000))
    #expect(profile.netExpenseRatio == 0.0018)
    #expect(profile.portfolioTurnover == nil)
    #expect(profile.dividendYield == 0.0045)
    #expect(profile.inceptionDate == MarketDay("1999-03-10"))
    #expect(profile.lastUpdated == ISO8601DateFormatter().date(from: "2026-12-18T00:01:00Z"))
    #expect(profile.isLeveraged == false)
  }

  @Test func decodesSectorsAndHoldings() throws {
    let profile = try decode(fixtureData())
    #expect(profile.sectors.count == 11)
    #expect(profile.sectors.first == .init(name: "INFORMATION TECHNOLOGY", weight: 0.516))
    #expect(profile.holdings.count == 104)
    #expect(profile.holdings.first == .init(symbol: "AAPL", description: "APPLE INC", weight: 0.0883))
  }

  @Test func holdingsWithoutASymbolAreNil() throws {
    let unnamed = try decode(fixtureData()).holdings.filter { $0.symbol == nil }
    #expect(unnamed.map(\.description) == ["FERROVIAL NV", "E-MINI NASDAQ 100 FUTURE DEC 26", "CASH", "EURO"])
  }

  @Test func lastUpdatedUsesTheNamedZone() throws {
    #expect(try decode(replacing: ["last_updated": "2026-12-18 00:01 US/Eastern"]).lastUpdated
      == ISO8601DateFormatter().date(from: "2026-12-18T05:01:00Z"))
    #expect(try decode(replacing: ["last_updated": "2026-12-18 00:01:30 UTC"]).lastUpdated
      == ISO8601DateFormatter().date(from: "2026-12-18T00:01:30Z"))
  }

  @Test(arguments: ["n/a", "None", "-", ""])
  func missingLastUpdatedIsNil(value: String) throws {
    #expect(try decode(replacing: ["last_updated": value]).lastUpdated == nil)
  }

  @Test(arguments: ["2026-12-18 00:01", "2026-12-18 00:01 Mars/Olympus", "2026-13-18 00:01 UTC", "2026-12-18 UTC", "yesterday"])
  func malformedLastUpdatedFailsDecoding(value: String) {
    #expect(throws: DecodingError.self) { try decode(replacing: ["last_updated": value]) }
  }

  @Test func leveragedFund() throws {
    #expect(try decode(replacing: ["leveraged": "YES"]).isLeveraged == true)
  }

  @Test(arguments: ["n/a", "None", "-", "", nil])
  func unavailableMetricsAreNil(placeholder: String?) throws {
    let profile = try decode(replacing: Dictionary(uniqueKeysWithValues: Self.metrics.map { ($0, placeholder as Any?) }))
    #expect(profile.netAssets == nil)
    #expect(profile.netExpenseRatio == nil)
    #expect(profile.portfolioTurnover == nil)
    #expect(profile.dividendYield == nil)
    #expect(profile.inceptionDate == nil)
    #expect(profile.lastUpdated == nil)
    #expect(profile.isLeveraged == nil)
    #expect(profile.holdings.count == 104)
  }

  @Test(arguments: [("net_assets", "12abc"), ("net_expense_ratio", "0.18%"), ("inception_date", "1999-02-30"), ("leveraged", "MAYBE")])
  func malformedMetricsFailDecoding(field: String, value: String) {
    #expect(throws: DecodingError.self) { try decode(replacing: [field: value]) }
  }

  @Test func malformedWeightsFailDecoding() {
    #expect(throws: DecodingError.self) { try decode(replacing: ["sectors": [["sector": "ENERGY", "weight": "5%"]]]) }
    #expect(throws: DecodingError.self) {
      try decode(replacing: ["holdings": [["symbol": "AAPL", "description": "APPLE INC", "weight": "x"]]])
    }
  }

  @Test(arguments: ["sectors", "holdings"])
  func missingListFailsDecoding(field: String) {
    #expect(throws: DecodingError.self) { try decode(replacing: [field: nil]) }
  }

  @Test func emptyObjectFailsDecoding() {
    #expect(throws: DecodingError.self) { try decode(Data("{}".utf8)) }
  }

  @Test func roundTripsIncludingMissingAndSmallValues() throws {
    let profile = try decode(fixtureData())
    #expect(try decode(JSONEncoder().encode(profile)) == profile)
    let small = ETFProfile(netAssets: nil, netExpenseRatio: 0.00001, portfolioTurnover: nil, dividendYield: nil, inceptionDate: nil,
                           lastUpdated: nil, isLeveraged: true, sectors: [.init(name: "ENERGY", weight: 0.00002)],
                           holdings: [.init(symbol: nil, description: "CASH", weight: -0.00003)])
    #expect(try decode(JSONEncoder().encode(small)) == small)
  }

  @Test func clientFetchesProfile() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "ETFProfileQQQ", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let profile = try await AlphaVantage.mocked(testIdentifier: testIdentifier).etfProfile(symbol: "QQQ")
    #expect(profile.holdings.count == 104)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "ETF_PROFILE")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "QQQ")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
