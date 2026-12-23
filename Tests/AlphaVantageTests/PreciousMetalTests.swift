//
//  PreciousMetalTests.swift
//
//  GOLD_SILVER_SPOT and GOLD_SILVER_HISTORY requests, decoding and client.
//  Fixtures (the demo key serves silver only):
//  - GoldSilverSpotSilver: https://www.alphavantage.co/query?function=GOLD_SILVER_SPOT&symbol=SILVER&apikey=demo
//    (fetched 2026-12-23), as sent.
//  - GoldSilverHistorySilverDaily: https://www.alphavantage.co/query?function=GOLD_SILVER_HISTORY&symbol=SILVER&interval=daily&apikey=demo
//    (fetched 2026-12-23), trimmed to the first 30 and last 5 prices.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct PreciousMetalTests {
  private static func queryItems(_ url: URL) -> [String: String] {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private static func fixture(_ name: String) throws -> Data {
    try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
  }

  private static func utc(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int, _ second: Int) throws -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
    return try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second)))
  }

  @Test func requestURLs() throws {
    #expect(try Self.queryItems(GoldSilverSpotRequest(metal: .gold).url) == ["function": "GOLD_SILVER_SPOT", "symbol": "GOLD"])
    #expect(try Self.queryItems(GoldSilverHistoryRequest(metal: .silver, interval: .weekly).url)
      == ["function": "GOLD_SILVER_HISTORY", "symbol": "SILVER", "interval": "weekly"])
  }

  @Test func decodesSpotPrice() throws {
    let spot = try GoldSilverSpotRequest(metal: .silver).responseDataTransformer(Self.fixture("GoldSilverSpotSilver"))
    #expect(try spot == PreciousMetalSpotPrice(nominal: "XAGUSD", timestamp: Self.utc(2026, 12, 23, 3, 39, 22),
                                               price: #require(Decimal(string: "41.2649220457"))))
  }

  @Test func spotPriceRoundTripsInAlphaVantageShape() throws {
    let data = try Self.fixture("GoldSilverSpotSilver")
    let spot = try JSONDecoder().decode(PreciousMetalSpotPrice.self, from: data)
    let encoded = try JSONDecoder().decode([String: String].self, from: JSONEncoder().encode(spot))
    #expect(try encoded == JSONDecoder().decode([String: String].self, from: data))
  }

  @Test(arguments: ["2026-12-23T03:39:22", "2026-12-23 03:39", "2026-12-23 24:00:00", "2026-02-30 03:39:22",
                    "2026-12-23 03:39:22 UTC", "2026-12-23  03:39:22", ""])
  func malformedTimestampsFailDecoding(timestamp: String) throws {
    let json = try JSONEncoder().encode(["nominal": "XAGUSD", "timestamp": timestamp, "price": "41.26"])
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(PreciousMetalSpotPrice.self, from: json) }
  }

  @Test(arguments: ["", "41.26USD", "None"])
  func malformedSpotPricesFailDecoding(price: String) throws {
    let json = try JSONEncoder().encode(["nominal": "XAGUSD", "timestamp": "2026-12-23 03:39:22", "price": price])
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(PreciousMetalSpotPrice.self, from: json) }
  }

  @Test func decodesHistory() throws {
    let history = try GoldSilverHistoryRequest(metal: .silver, interval: .daily)
      .responseDataTransformer(Self.fixture("GoldSilverHistorySilverDaily"))
    #expect(history.nominal == "XAGUSD")
    #expect(history.prices.count == 35)
    #expect(try history.prices.first == PreciousMetalPrice(date: #require(MarketDay("2026-12-22")),
                                                           price: #require(Decimal(string: "41.6396980222"))))
    #expect(try history.prices.last == PreciousMetalPrice(date: #require(MarketDay("2012-01-02")), price: #require(Decimal(string: "27.8"))))
    #expect(try JSONDecoder().decode(PreciousMetalHistory.self, from: JSONEncoder().encode(history)) == history)
  }

  @Test(arguments: [#"{"date": "2026-12-22", "price": "."}"#, #"{"date": "2026-12-22"}"#, #"{"date": "2026/12/22", "price": "1"}"#])
  func malformedHistoryPricesFailDecoding(json: String) {
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(PreciousMetalPrice.self, from: Data(json.utf8)) }
  }

  @Test func clientFetchesSpotPrice() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GoldSilverSpotSilver", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let spot = try await AlphaVantage.mocked(testIdentifier: identifier).goldSilverSpot(.silver)
    #expect(spot.nominal == "XAGUSD")
    #expect(try Self.queryItems(#require(captured.withLock { $0 })) == ["function": "GOLD_SILVER_SPOT", "symbol": "SILVER", "apikey": "demo"])
  }

  @Test func clientFetchesHistory() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GoldSilverHistorySilverDaily", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let history = try await AlphaVantage.mocked(testIdentifier: identifier).goldSilverHistory(.silver, interval: .daily)
    #expect(history.prices.count == 35)
    #expect(try Self.queryItems(#require(captured.withLock { $0 }))
      == ["function": "GOLD_SILVER_HISTORY", "symbol": "SILVER", "interval": "daily", "apikey": "demo"])
  }
}
