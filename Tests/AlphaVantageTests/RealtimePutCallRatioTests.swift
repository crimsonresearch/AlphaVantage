//
//  RealtimePutCallRatioTests.swift
//
//  REALTIME_PUT_CALL_RATIO request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=REALTIME_PUT_CALL_RATIO&symbol=IBM&apikey=demo (2026-11-23).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct RealtimePutCallRatioTests {
  private func decodeFixture() throws -> PutCallRatio {
    let data = try Bundle.module.mockData(forResource: "RealtimePutCallRatio", withExtension: "json", subdirectory: "TestData")
    return try RealtimePutCallRatioRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: RealtimePutCallRatioRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "REALTIME_PUT_CALL_RATIO"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesFullChain() throws {
    let ratios = try decodeFixture()
    #expect(ratios.symbol == "IBM")
    #expect(ratios.fullChain == 0.56)
  }

  @Test func decodesEveryExpiration() throws {
    let expirations = try decodeFixture().byExpiration
    #expect(expirations.count == 19)
    #expect(try expirations.first == PutCallRatio.Expiration(date: #require(MarketDay("2026-11-27")), ratio: 0.37))
    #expect(try expirations.last == PutCallRatio.Expiration(date: #require(MarketDay("2029-01-19")), ratio: 1.27))
  }

  @Test func expirationsAreChronological() throws {
    let dates = try decodeFixture().byExpiration.map(\.date)
    #expect(dates == dates.sorted())
    #expect(Set(dates).count == dates.count)
  }

  @Test func lookUpByExpiration() throws {
    let ratios = try decodeFixture()
    #expect(try ratios.ratio(for: #require(MarketDay("2028-01-21"))) == 5.54)
    #expect(try ratios.ratio(for: #require(MarketDay("2027-01-15"))) == 1.19)
    #expect(try ratios.ratio(for: #require(MarketDay("2027-01-16"))) == nil)
  }

  @Test func ratiosAreNonNegativeDoubles() throws {
    let ratios = try decodeFixture()
    let _: Double = ratios.fullChain
    #expect(ratios.fullChain >= 0)
    #expect(ratios.byExpiration.compactMap(\.ratio).allSatisfy { $0 >= 0 })
  }

  @Test(arguments: [
    #"{"symbol": "IBM", "put_call_ratio_full_chain": "n/a", "put_call_ratio_by_expiration": []}"#,
    #"{"symbol": "IBM", "put_call_ratio_full_chain": "0.56", "put_call_ratio_by_expiration": [{"date": "2026-13-01", "value": "1"}]}"#,
    #"{"symbol": "IBM", "put_call_ratio_full_chain": "0.56", "put_call_ratio_by_expiration": [{"date": "2026-11-27", "value": "n/a"}]}"#,
    #"{"symbol": "IBM", "put_call_ratio_full_chain": "0.56"}"#,
  ])
  func malformedResponsesFailDecoding(json: String) {
    #expect(throws: DecodingError.self) {
      try RealtimePutCallRatioRequest(symbol: "IBM").responseDataTransformer(Data(json.utf8))
    }
  }

  @Test func roundTripsThroughAlphaVantageShape() throws {
    let ratios = try decodeFixture()
    let json = try #require(String(data: JSONEncoder().encode(ratios), encoding: .utf8))
    #expect(json.contains(#""put_call_ratio_full_chain":"0.56""#))
    #expect(try JSONDecoder().decode(PutCallRatio.self, from: JSONEncoder().encode(ratios)) == ratios)
  }

  @Test func clientFetchesRatios() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "RealtimePutCallRatio", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let ratios = try await api.realtimePutCallRatio(symbol: "IBM")
    #expect(ratios.byExpiration.count == 19)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "REALTIME_PUT_CALL_RATIO")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
