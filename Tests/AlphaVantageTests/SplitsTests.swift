//
//  SplitsTests.swift
//
//  SPLITS request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=SPLITS&symbol=IBM&apikey=demo (fetched 2026-12-18), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct SplitsTests {
  private static let fields = ["effective_date": "1999-05-27", "split_factor": "2.0000"]

  private func decodeFixture() throws -> Splits {
    let data = try Bundle.module.mockData(forResource: "SplitsIBM", withExtension: "json", subdirectory: "TestData")
    return try SplitsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  private func decode(_ fields: [String: String]) throws -> Split {
    try JSONDecoder().decode(Split.self, from: JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: SplitsRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "SPLITS"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesFixture() throws {
    let history = try decodeFixture()
    #expect(history.symbol == "IBM")
    #expect(try history.splits == [
      Split(effectiveDate: #require(MarketDay("2021-11-04")), factor: #require(Decimal(string: "1.046"))),
      Split(effectiveDate: #require(MarketDay("1999-05-27")), factor: 2),
    ])
  }

  @Test func decodesReverseSplit() throws {
    #expect(try decode(["effective_date": "2021-08-02", "split_factor": "0.1250"]).factor == Decimal(string: "0.125"))
  }

  @Test(arguments: ["effective_date", "split_factor"], ["None", "", nil])
  func missingValuesFailDecoding(field: String, value: String?) {
    var fields = Self.fields
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test(arguments: [("effective_date", "1999-02-30"), ("split_factor", "2:1"), ("split_factor", "2.0x")])
  func malformedValuesFailDecoding(field: String, value: String) {
    var fields = Self.fields
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test func noSplitsIsAnEmptyList() throws {
    let history = try SplitsRequest(symbol: "X").responseDataTransformer(Data(#"{"symbol": "X", "data": []}"#.utf8))
    #expect(history.splits.isEmpty)
  }

  @Test func emptyObjectFailsDecoding() {
    #expect(throws: DecodingError.self) { try SplitsRequest(symbol: "X").responseDataTransformer(Data("{}".utf8)) }
  }

  @Test func roundTripsInAlphaVantageShape() throws {
    let history = try decodeFixture()
    #expect(try JSONDecoder().decode(Splits.self, from: JSONEncoder().encode(history)) == history)
    let latest = try JSONEncoder().encode(#require(history.splits.first))
    #expect(try JSONDecoder().decode([String: String].self, from: latest) == ["effective_date": "2021-11-04", "split_factor": "1.046"])
  }

  @Test func clientFetchesSplits() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "SplitsIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let history = try await AlphaVantage.mocked(testIdentifier: testIdentifier).splits(symbol: "IBM")
    #expect(history.splits.count == 2)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "SPLITS")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
