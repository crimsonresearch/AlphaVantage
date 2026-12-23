//
//  HistoricalPutCallRatioTests.swift
//
//  HISTORICAL_PUT_CALL_RATIO request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=HISTORICAL_PUT_CALL_RATIO&symbol=IBM&date=2026-03-12&apikey=demo
//  (fetched 2026-11-23), full response. It includes an expiration whose value is `null`.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct HistoricalPutCallRatioTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> PutCallRatio {
    let data = try Bundle.module.mockData(forResource: "HistoricalPutCallRatio20260312", withExtension: "json", subdirectory: "TestData")
    return try HistoricalPutCallRatioRequest(symbol: "IBM").responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func dateIsOmittedByDefault() throws {
    #expect(try queryItems(HistoricalPutCallRatioRequest(symbol: "IBM").url) == ["function": "HISTORICAL_PUT_CALL_RATIO", "symbol": "IBM"])
  }

  @Test func dateIsSent() throws {
    let items = try queryItems(HistoricalPutCallRatioRequest(symbol: "IBM", date: MarketDay("2026-03-12")).url)
    #expect(items == ["function": "HISTORICAL_PUT_CALL_RATIO", "symbol": "IBM", "date": "2026-03-12"])
  }

  @Test func dateBoundary() throws {
    _ = try HistoricalPutCallRatioRequest(symbol: "IBM", date: MarketDay("2008-01-01"))
    let early = try #require(MarketDay("2007-12-31"))
    #expect(throws: AlphaVantageError.self) { try HistoricalPutCallRatioRequest(symbol: "IBM", date: early) }
  }

  // MARK: - Decoding

  @Test func decodesHeader() throws {
    let ratios = try decodeFixture()
    #expect(ratios.symbol == "IBM")
    #expect(ratios.date == MarketDay("2026-03-12"))
    #expect(ratios.fullChain == 3.93)
  }

  @Test func decodesExpirations() throws {
    let expirations = try decodeFixture().byExpiration
    #expect(expirations.count == 21)
    #expect(try expirations.first == PutCallRatio.Expiration(date: #require(MarketDay("2026-03-13")), ratio: 0.36))
    #expect(try expirations.last == PutCallRatio.Expiration(date: #require(MarketDay("2028-12-15")), ratio: 0.19))
    let dates = expirations.map(\.date)
    #expect(dates == dates.sorted())
    // Expirations start after the trading day.
    let tradingDay = try #require(MarketDay("2026-03-12"))
    #expect(dates.allSatisfy { $0 > tradingDay })
  }

  @Test func nullRatioDecodesAsNil() throws {
    let ratios = try decodeFixture()
    let november = try #require(ratios.byExpiration.first { $0.date == MarketDay("2026-11-20") })
    #expect(november.ratio == nil)
    #expect(ratios.byExpiration.filter { $0.ratio == nil }.count == 1)
    #expect(try ratios.ratio(for: #require(MarketDay("2026-11-20"))) == nil)
    #expect(try ratios.ratio(for: #require(MarketDay("2026-03-20"))) == 17.24)
  }

  @Test func realtimeResponseHasNoDate() throws {
    let data = try Bundle.module.mockData(forResource: "RealtimePutCallRatio", withExtension: "json", subdirectory: "TestData")
    #expect(try RealtimePutCallRatioRequest(symbol: "IBM").responseDataTransformer(data).date == nil)
  }

  @Test func roundTripsIncludingNullAndDate() throws {
    let ratios = try decodeFixture()
    let encoded = try JSONEncoder().encode(ratios)
    #expect(try JSONDecoder().decode(PutCallRatio.self, from: encoded) == ratios)
    let json = try #require(String(data: encoded, encoding: .utf8))
    #expect(json.contains(#""date":"2026-03-12""#))
    #expect(json.contains(#""value":null"#))
  }

  // MARK: - Client

  @Test func clientSendsDateAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "HistoricalPutCallRatio20260312", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let ratios = try await api.historicalPutCallRatio(symbol: "IBM", date: MarketDay("2026-03-12"))
    #expect(ratios.fullChain == 3.93)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "HISTORICAL_PUT_CALL_RATIO")
    #expect(items["date"] == "2026-03-12")
    #expect(items["apikey"] == "demo")
  }
}
