//
//  RealtimeVolumeOpenInterestRatioTests.swift
//
//  REALTIME_VOLUME_OPEN_INTEREST_RATIO request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=REALTIME_VOLUME_OPEN_INTEREST_RATIO&symbol=NVDA&apikey=demo
//  (2026-11-23). The full response is 4,750 contracts (1.36 MB, 1,194 with a null ratio); trimmed to 33 in
//  original order: the first 20, the two highest ratios, a zero, every 200th null and the last 4.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct RealtimeVolumeOpenInterestRatioTests {
  private func decodeFixture() throws -> VolumeOpenInterestRatio {
    let data = try Bundle.module.mockData(forResource: "RealtimeVolumeOpenInterestRatio", withExtension: "json", subdirectory: "TestData")
    return try RealtimeVolumeOpenInterestRatioRequest(symbol: "NVDA").responseDataTransformer(data)
  }

  @Test func requestURL() throws {
    let url = try RealtimeVolumeOpenInterestRatioRequest(symbol: "NVDA").url
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "REALTIME_VOLUME_OPEN_INTEREST_RATIO"),
                      URLQueryItem(name: "symbol", value: "NVDA")])
  }

  @Test func decodesContracts() throws {
    let ratios = try decodeFixture()
    #expect(ratios.symbol == "NVDA")
    #expect(ratios.contracts.count == 33)
    let first = try #require(ratios.contracts.first)
    #expect(first.contractID == "NVDA261123C00085000")
    #expect(first.symbol == "NVDA")
    #expect(first.expiration == MarketDay("2026-11-23"))
    #expect(first.strike == Decimal(string: "85"))
    #expect(first.type == .call)
    #expect(first.date == MarketDay("2026-11-23"))
    #expect(first.ratio == 1.63157895)
  }

  @Test func nullRatioDecodesAsNil() throws {
    let contracts = try decodeFixture().contracts
    #expect(contracts.filter { $0.ratio == nil }.count == 7)
    let last = try #require(contracts.last)
    #expect(last.contractID == "NVDA290119P00480000")
    #expect(last.ratio == nil)
  }

  @Test func zeroAndExtremeRatios() throws {
    let contracts = try decodeFixture().contracts
    #expect(contracts.first { $0.contractID == "NVDA261125C00103000" }?.ratio == 0)
    #expect(contracts.first { $0.contractID == "NVDA261125P00190000" }?.ratio == 1607)
    #expect(contracts.first { $0.contractID == "NVDA261125P00185000" }?.ratio == 1190.5)
    #expect(contracts.compactMap(\.ratio).allSatisfy { $0 >= 0 })
  }

  @Test func sortedByExpirationThenStrike() throws {
    let keys = try decodeFixture().contracts.map { ($0.expiration, $0.strike) }
    #expect(zip(keys, keys.dropFirst()).allSatisfy { $0 <= $1 })
  }

  @Test func typesFollowTheCurrencyRule() throws {
    let contract = try #require(decodeFixture().contracts.first)
    let _: Decimal = contract.strike
    let _: Double? = contract.ratio
  }

  private static let fields: [String: String] = [
    "contractID": "NVDA261123C00085000", "symbol": "NVDA", "expiration": "2026-11-23", "strike": "85.00",
    "type": "call", "date": "2026-11-23", "volume_open_interest_ratio": "1.63157895",
  ]

  @Test func emptyRatioDecodesAsNil() throws {
    var fields = Self.fields
    fields["volume_open_interest_ratio"] = ""
    #expect(try JSONDecoder().decode(VolumeOpenInterestRatio.Contract.self, from: JSONEncoder().encode(fields)).ratio == nil)
  }

  @Test(arguments: [("volume_open_interest_ratio", "inf"), ("volume_open_interest_ratio", "1.6e1"), ("strike", "85,00"),
                    ("type", "Call"), ("expiration", "2026-11-31"), ("date", "")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = Self.fields
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(VolumeOpenInterestRatio.Contract.self, from: data) }
  }

  @Test func roundTripsIncludingNull() throws {
    let ratios = try decodeFixture()
    let encoded = try JSONEncoder().encode(ratios)
    #expect(try JSONDecoder().decode(VolumeOpenInterestRatio.self, from: encoded) == ratios)
    #expect(try #require(String(data: encoded, encoding: .utf8)).contains(#""volume_open_interest_ratio":null"#))
  }

  @Test func clientFetchesRatios() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "RealtimeVolumeOpenInterestRatio", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let ratios = try await api.realtimeVolumeOpenInterestRatio(symbol: "NVDA")
    #expect(ratios.contracts.count == 33)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "REALTIME_VOLUME_OPEN_INTEREST_RATIO")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "NVDA")))
  }
}
