//
//  RealtimeBulkBidAskTests.swift
//
//  REALTIME_BULK_BID_ASK_PRICES request validation, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=REALTIME_BULK_BID_ASK_PRICES&symbol=MSFT,AAPL,IBM&apikey=demo
//  (premium endpoint; Alpha Vantage labels the demo's sample data illustrative, but it shows the schema).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct RealtimeBulkBidAskTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> [RealtimeBidAsk] {
    let data = try Bundle.module.mockData(forResource: "RealtimeBulkBidAsk", withExtension: "json", subdirectory: "TestData")
    return try RealtimeBulkBidAskRequest(symbols: ["MSFT"]).responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func joinsSymbolsWithCommas() throws {
    let url = try RealtimeBulkBidAskRequest(symbols: ["MSFT", " AAPL ", "IBM"]).url
    #expect(queryItems(url) == ["function": "REALTIME_BULK_BID_ASK_PRICES", "symbol": "MSFT,AAPL,IBM"])
  }

  @Test func acceptsOneHundredAndRejectsOneHundredOne() throws {
    _ = try RealtimeBulkBidAskRequest(symbols: (1 ... 100).map { "S\($0)" })
    #expect(throws: AlphaVantageError.self) {
      try RealtimeBulkBidAskRequest(symbols: (1 ... 101).map { "S\($0)" })
    }
  }

  @Test(arguments: [[String](), [""], ["MSFT", "  "], ["MSFT,AAPL"]])
  func rejectsInvalidSymbolLists(symbols: [String]) {
    #expect(throws: AlphaVantageError.self) {
      try RealtimeBulkBidAskRequest(symbols: symbols)
    }
  }

  @Test func errorNamesTheEndpoint() {
    do {
      _ = try RealtimeBulkBidAskRequest(symbols: [])
      Issue.record("Expected an error")
    } catch {
      #expect(error.localizedDescription.contains("REALTIME_BULK_BID_ASK_PRICES"))
    }
  }

  // MARK: - Decoding

  @Test func decodesAllQuotes() throws {
    let quotes = try decodeFixture()
    #expect(quotes.map(\.symbol) == ["MSFT", "AAPL", "IBM"])
  }

  @Test func decodesFields() throws {
    let msft = try #require(decodeFixture().first)
    #expect(msft.bidPrice == Decimal(string: "417.61"))
    #expect(msft.bidSize == 3)
    #expect(msft.askPrice == Decimal(string: "417.62"))
    #expect(msft.askSize == 5)
    #expect(msft.spread == Decimal(string: "0.01"))
  }

  @Test func spreadIsExact() throws {
    // Decimal keeps 236.1 - 236.0 exactly 0.1; Double would give 0.09999999999999432.
    let aapl = try #require(decodeFixture().first { $0.symbol == "AAPL" })
    #expect(aapl.spread == Decimal(string: "0.1"))
  }

  @Test func timestampIsEasternWithMilliseconds() throws {
    // "2024-10-18 19:54:00.879" US/Eastern is EDT (UTC-4) in October.
    let ibm = try #require(decodeFixture().last)
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let expected = try #require(formatter.date(from: "2024-10-18T23:54:00.879Z"))
    #expect(abs(ibm.timestamp.timeIntervalSince(expected)) < 0.0005)
  }

  @Test(arguments: [("bid_price", "12abc"), ("bid_size", "3.5"), ("ask_price", ""), ("ask_size", "n/a"),
                    ("timestamp", "yesterday")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = ["symbol": "X", "timestamp": "2024-10-18 19:59:55.291", "bid_price": "1", "bid_size": "1",
                  "ask_price": "1", "ask_size": "1"]
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(RealtimeBidAsk.self, from: data) }
  }

  @Test func currencyIsDecimal() throws {
    let quote = try #require(decodeFixture().first)
    let _: [Decimal] = [quote.bidPrice, quote.askPrice, quote.spread]
    let _: [Int64] = [quote.bidSize, quote.askSize]
  }

  @Test func premiumNoticeFailsDecoding() {
    let data = Data(#"{"Information": "Thank you for using Alpha Vantage! This is a premium endpoint."}"#.utf8)
    #expect(throws: DecodingError.self) {
      try RealtimeBulkBidAskRequest(symbols: ["MSFT"]).responseDataTransformer(data)
    }
  }

  // MARK: - Client

  @Test func clientSendsSymbolsAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "RealtimeBulkBidAsk", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let quotes = try await api.realtimeBulkBidAsk(symbols: ["MSFT", "AAPL", "IBM"])
    #expect(quotes.count == 3)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "REALTIME_BULK_BID_ASK_PRICES")
    #expect(items["symbol"] == "MSFT,AAPL,IBM")
    #expect(items["apikey"] == "demo")
  }
}
