//
//  SharesOutstandingTests.swift
//
//  SHARES_OUTSTANDING request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=SHARES_OUTSTANDING&symbol=MSFT&apikey=demo (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct SharesOutstandingTests {
  private func decodeFixture() throws -> SharesOutstanding {
    let data = try Bundle.module.mockData(forResource: "SharesOutstandingMSFT", withExtension: "json", subdirectory: "TestData")
    return try SharesOutstandingRequest(symbol: "MSFT").responseDataTransformer(data)
  }

  private func decode(_ fields: [String: String?]) throws -> SharesOutstandingQuarter {
    try JSONDecoder().decode(SharesOutstandingQuarter.self, from: JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: SharesOutstandingRequest(symbol: "MSFT").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "SHARES_OUTSTANDING"), URLQueryItem(name: "symbol", value: "MSFT")])
  }

  @Test func decodesFixture() throws {
    let shares = try decodeFixture()
    #expect(shares.symbol == "MSFT")
    #expect(shares.quarters.count == 73)
    #expect(try shares.quarters.first == SharesOutstandingQuarter(date: #require(MarketDay("2026-09-30")), diluted: 7446000000, basic: 7446000000))
    #expect(try shares.quarters.last == SharesOutstandingQuarter(date: #require(MarketDay("2008-09-30")), diluted: 9183000000, basic: 9084000000))
  }

  @Test(arguments: ["None", "", nil] as [String?])
  func unavailableCountsAreNil(value: String?) throws {
    let quarter = try decode(["date": "2026-09-30", "shares_outstanding_diluted": value, "shares_outstanding_basic": "1"])
    #expect(quarter.diluted == nil)
    #expect(quarter.basic == 1)
  }

  @Test(arguments: ["7446000000.5", "1e9", "12abc", "99999999999999999999"])
  func malformedCountsFailDecoding(value: String) {
    #expect(throws: DecodingError.self) {
      try decode(["date": "2026-09-30", "shares_outstanding_diluted": value, "shares_outstanding_basic": "1"])
    }
  }

  @Test func missingDateFailsDecoding() {
    #expect(throws: DecodingError.self) { try decode(["shares_outstanding_diluted": "1", "shares_outstanding_basic": "1"]) }
  }

  @Test func roundTrips() throws {
    let shares = try decodeFixture()
    #expect(try JSONDecoder().decode(SharesOutstanding.self, from: JSONEncoder().encode(shares)) == shares)
  }

  @Test func clientFetchesSharesOutstanding() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "SharesOutstandingMSFT", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let shares = try await AlphaVantage.mocked(testIdentifier: identifier).sharesOutstanding(symbol: "MSFT")
    #expect(shares.quarters.count == 73)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "SHARES_OUTSTANDING")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "MSFT")))
  }
}
