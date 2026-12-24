//
//  HistoricalVolumeOpenInterestRatioTests.swift
//
//  HISTORICAL_VOLUME_OPEN_INTEREST_RATIO request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=HISTORICAL_VOLUME_OPEN_INTEREST_RATIO&symbol=NVDA&date=2026-04-06&apikey=demo
//  (fetched 2026-11-23). The full response is 4,314 contracts across 27 expirations (981 null ratios); trimmed to
//  25 in original order: the first 16, the highest ratio, every 200th null and the last 4.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct HistoricalVolumeOpenInterestRatioTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> VolumeOpenInterestRatio {
    let data = try Bundle.module.mockData(forResource: "HistoricalVolumeOpenInterestRatio20260406", withExtension: "json",
                                          subdirectory: "TestData")
    return try HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA").responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func dateIsOmittedByDefault() throws {
    #expect(try queryItems(HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA").url)
      == ["function": "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO", "symbol": "NVDA"])
  }

  @Test func dateIsSent() throws {
    let items = try queryItems(HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA", date: MarketDay("2026-04-06")).url)
    #expect(items == ["function": "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO", "symbol": "NVDA", "date": "2026-04-06"])
  }

  @Test func dateBoundary() throws {
    _ = try HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA", date: MarketDay("2008-01-01"))
    let early = try #require(MarketDay("2007-12-31"))
    #expect(throws: AlphaVantageError.self) { try HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA", date: early) }
  }

  // MARK: - Decoding

  @Test func decodesHeaderAndContracts() throws {
    let ratios = try decodeFixture()
    #expect(ratios.symbol == "NVDA")
    #expect(ratios.date == MarketDay("2026-04-06"))
    #expect(ratios.contracts.count == 25)
    let first = try #require(ratios.contracts.first)
    #expect(first.contractID == "NVDA260406C00105000")
    #expect(first.expiration == MarketDay("2026-04-06"))
    #expect(first.strike == 105)
    #expect(first.type == .call)
    #expect(first.ratio == 60)
    #expect(ratios.contracts.allSatisfy { $0.date == MarketDay("2026-04-06") })
  }

  @Test func nullZeroAndExtremeRatios() throws {
    let contracts = try decodeFixture().contracts
    #expect(contracts.filter { $0.ratio == nil }.count == 6)
    #expect(contracts.filter { $0.ratio == 0 }.count == 6)
    #expect(contracts.first { $0.contractID == "NVDA260522P00185000" }?.ratio == 512.5)
    #expect(contracts.last?.contractID == "NVDA281215P00380000")
    #expect(contracts.last?.ratio == 0)
  }

  @Test func sortedByExpirationThenStrike() throws {
    let keys = try decodeFixture().contracts.map { ($0.expiration, $0.strike) }
    #expect(zip(keys, keys.dropFirst()).allSatisfy { $0 <= $1 })
  }

  @Test func realtimeResponseHasNoDate() throws {
    let data = try Bundle.module.mockData(forResource: "RealtimeVolumeOpenInterestRatio", withExtension: "json", subdirectory: "TestData")
    #expect(try RealtimeVolumeOpenInterestRatioRequest(symbol: "NVDA").responseDataTransformer(data).date == nil)
  }

  @Test func malformedDateFailsDecoding() {
    let json = #"{"symbol": "NVDA", "date": "2026-04-31", "data": []}"#
    #expect(throws: DecodingError.self) {
      try HistoricalVolumeOpenInterestRatioRequest(symbol: "NVDA").responseDataTransformer(Data(json.utf8))
    }
  }

  @Test func roundTripsIncludingDate() throws {
    let ratios = try decodeFixture()
    let encoded = try JSONEncoder().encode(ratios)
    #expect(try JSONDecoder().decode(VolumeOpenInterestRatio.self, from: encoded) == ratios)
    #expect(try #require(String(data: encoded, encoding: .utf8)).contains(#""date":"2026-04-06""#))
  }

  // MARK: - Client

  @Test func clientSendsDateAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "HistoricalVolumeOpenInterestRatio20260406", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let ratios = try await api.historicalVolumeOpenInterestRatio(symbol: "NVDA", date: MarketDay("2026-04-06"))
    #expect(ratios.contracts.count == 25)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO")
    #expect(items["date"] == "2026-04-06")
    #expect(items["apikey"] == "demo")
  }
}
