//
//  SymbolSearchFixtureTests.swift
//
//  Decodes current SYMBOL_SEARCH responses with the strict number and time-zone decoders.
//  Fixtures (2026-11-22):
//    SymbolSearchBA:   https://www.alphavantage.co/query?function=SYMBOL_SEARCH&keywords=BA&apikey=demo
//    SymbolSearchSAIC: https://www.alphavantage.co/query?function=SYMBOL_SEARCH&keywords=SAIC&apikey=demo
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct SymbolSearchFixtureTests {
  private func decode(_ fixture: String) throws -> [SearchSymbol] {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try SymbolSearchRequest(query: "x").responseDataTransformer(data)
  }

  @Test(arguments: ["tesco", "tencent", "BA", "SAIC", "Microsoft Corp", "S&P 500"])
  func keywordsAreSentAndEncoded(keywords: String) throws {
    let url = try SymbolSearchRequest(query: keywords).url
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "SYMBOL_SEARCH"), URLQueryItem(name: "keywords", value: keywords)])
  }

  @Test func decodesMixedResults() throws {
    let matches = try decode("SymbolSearchBA")
    #expect(matches.count == 10)
    #expect(matches.map(\.symbol).prefix(4) == ["BA", "BA.LON", "BA69.LON", "BA3.FRK"])
    #expect(Set(matches.map(\.type)) == ["Equity", "ETF", "Mutual Fund"])
    #expect(Set(matches.map(\.currency)) == ["USD", "GBX", "GBP", "EUR", "CAD"])
  }

  @Test func decodesExactMatchFirst() throws {
    let boeing = try #require(decode("SymbolSearchBA").first)
    #expect(boeing.symbol == "BA")
    #expect(boeing.region == "United States")
    #expect(boeing.marketOpen == "09:30")
    #expect(boeing.marketClose == "16:00")
    #expect(boeing.matchScore == 1.0)
    #expect(boeing.timeZone.secondsFromGMT() == -4 * 3600)
  }

  @Test func matchScoresAreDescendingAndInRange() throws {
    for fixture in ["SymbolSearchBA", "SymbolSearchSAIC"] {
      let scores = try decode(fixture).map(\.matchScore)
      #expect(scores == scores.sorted(by: >), "\(fixture)")
      #expect(scores.allSatisfy { (0 ... 1).contains($0) }, "\(fixture)")
    }
  }

  @Test func decodesFractionalAndAsianOffsets() throws {
    let matches = try decode("SymbolSearchSAIC")
    let offsets = Dictionary(uniqueKeysWithValues: matches.map { ($0.symbol, $0.timeZone.secondsFromGMT()) })
    #expect(offsets["SAIC"] == -4 * 3600)
    #expect(offsets["SAICAPI.BSE"] == 5 * 3600 + 30 * 60) // "UTC+5.5"
    #expect(offsets["600104.SHH"] == 8 * 3600) // "UTC+08"
  }

  @Test func decodesEuropeanOffsets() throws {
    let matches = try decode("SymbolSearchBA")
    let london = try #require(matches.first { $0.symbol == "BA.LON" })
    let frankfurt = try #require(matches.first { $0.symbol == "BA3.FRK" })
    #expect(london.timeZone.secondsFromGMT() == 3600)
    #expect(frankfurt.timeZone.secondsFromGMT() == 2 * 3600)
  }

  @Test func rateLimitNoticeFailsDecoding() {
    // What the demo key returns past 2 requests per second.
    let data = Data(#"{"Information": "Please query the demo URLs at no more than 2 requests per second."}"#.utf8)
    #expect(throws: DecodingError.self) {
      try SymbolSearchRequest(query: "BA").responseDataTransformer(data)
    }
  }

  @Test func clientSearches() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "SymbolSearchSAIC", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let matches = try await api.symbolSearch(query: "SAIC")
    #expect(matches.map(\.symbol) == ["SAIC", "SAICAPI.BSE", "600104.SHH"])
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "keywords", value: "SAIC")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
