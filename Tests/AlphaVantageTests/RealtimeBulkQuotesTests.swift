//
//  RealtimeBulkQuotesTests.swift
//
//  REALTIME_BULK_QUOTES request validation, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=REALTIME_BULK_QUOTES&symbol=MSFT,AAPL,IBM&apikey=demo
//  (premium endpoint; Alpha Vantage labels the demo's sample data illustrative, but it shows the schema).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct RealtimeBulkQuotesTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> [RealtimeBulkQuote] {
    let data = try Bundle.module.mockData(forResource: "RealtimeBulkQuotes", withExtension: "json", subdirectory: "TestData")
    return try RealtimeBulkQuotesRequest(symbols: ["MSFT"]).responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func joinsSymbolsWithCommas() throws {
    let url = try RealtimeBulkQuotesRequest(symbols: ["MSFT", " AAPL ", "IBM"]).url
    #expect(queryItems(url) == ["function": "REALTIME_BULK_QUOTES", "symbol": "MSFT,AAPL,IBM"])
  }

  @Test func acceptsExactlyOneHundredSymbols() throws {
    let symbols = (1 ... 100).map { "S\($0)" }
    let items = try queryItems(RealtimeBulkQuotesRequest(symbols: symbols).url)
    #expect(items["symbol"]?.split(separator: ",").count == 100)
  }

  @Test func rejectsMoreThanOneHundredSymbols() {
    #expect(throws: AlphaVantageError.self) {
      try RealtimeBulkQuotesRequest(symbols: (1 ... 101).map { "S\($0)" })
    }
  }

  @Test(arguments: [[String](), [""], ["MSFT", "  "], ["MSFT,AAPL"]])
  func rejectsInvalidSymbolLists(symbols: [String]) {
    #expect(throws: AlphaVantageError.self) {
      try RealtimeBulkQuotesRequest(symbols: symbols)
    }
  }

  // MARK: - Decoding

  @Test func decodesAllQuotes() throws {
    let quotes = try decodeFixture()
    #expect(quotes.map(\.symbol) == ["MSFT", "AAPL", "IBM"])
  }

  @Test func decodesQuoteFields() throws {
    let msft = try #require(decodeFixture().first)
    #expect(msft.open == Decimal(string: "417.61"))
    #expect(msft.high == Decimal(string: "419.649"))
    #expect(msft.low == Decimal(string: "416.2601"))
    #expect(msft.close == Decimal(string: "418.16"))
    #expect(msft.volume == 17145307)
    #expect(msft.previousClose == Decimal(string: "416.72"))
    #expect(msft.change == Decimal(string: "1.44"))
    #expect(msft.changePercent == 0.3456)
    #expect(msft.extendedHoursQuote == Decimal(string: "418.1"))
    #expect(msft.extendedHoursChange == Decimal(string: "-0.06"))
    #expect(msft.extendedHoursChangePercent == -0.01435)
  }

  @Test func timestampIsEasternWithMilliseconds() throws {
    // "2024-10-18 19:59:55.291" US/Eastern is EDT (UTC-4) in October.
    let msft = try #require(decodeFixture().first)
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    let expected = try #require(formatter.date(from: "2024-10-18T23:59:55.291Z"))
    #expect(abs(msft.timestamp.timeIntervalSince(expected)) < 0.0005)
  }

  @Test func negativeChangeDecodes() throws {
    let ibm = try #require(decodeFixture().last)
    #expect(ibm.change == Decimal(string: "-0.66"))
    #expect(ibm.changePercent == -0.2834)
  }

  private static let requiredFields: [String: String] = [
    "symbol": "X", "timestamp": "2024-10-18 19:59:55.291", "open": "1", "high": "1", "low": "1", "close": "1",
    "volume": "1", "previous_close": "1", "change": "0", "change_percent": "0",
  ]

  @Test func extendedHoursFieldsMayBeMissingOrEmpty() throws {
    let missing = try JSONDecoder().decode(RealtimeBulkQuote.self, from: JSONEncoder().encode(Self.requiredFields))
    #expect(missing.extendedHoursQuote == nil && missing.extendedHoursChange == nil && missing.extendedHoursChangePercent == nil)

    var fields = Self.requiredFields
    fields["extended_hours_quote"] = ""
    fields["extended_hours_change"] = ""
    fields["extended_hours_change_percent"] = ""
    let empty = try JSONDecoder().decode(RealtimeBulkQuote.self, from: JSONEncoder().encode(fields))
    #expect(empty.extendedHoursQuote == nil && empty.extendedHoursChangePercent == nil)
  }

  @Test(arguments: [("close", "12abc"), ("volume", "1.5"), ("change_percent", "0.3%"),
                    ("timestamp", "18/10/2024 19:59"), ("extended_hours_quote", "n/a")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = Self.requiredFields
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(RealtimeBulkQuote.self, from: data) }
  }

  @Test func premiumNoticeFailsDecoding() {
    // What a free key gets back: no `data` array.
    let data = Data(#"{"Information": "Thank you for using Alpha Vantage! This is a premium endpoint."}"#.utf8)
    #expect(throws: DecodingError.self) {
      try RealtimeBulkQuotesRequest(symbols: ["MSFT"]).responseDataTransformer(data)
    }
  }

  // MARK: - Client

  @Test func clientSendsSymbolsAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "RealtimeBulkQuotes", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let quotes = try await api.realtimeBulkQuotes(symbols: ["MSFT", "AAPL", "IBM"])
    #expect(quotes.count == 3)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "REALTIME_BULK_QUOTES")
    #expect(items["symbol"] == "MSFT,AAPL,IBM")
    #expect(items["apikey"] == "demo")
  }

  @Test func clientRejectsTooManySymbolsWithoutSending() async {
    let api = AlphaVantage.mocked(testIdentifier: UUID().uuidString)
    await #expect(throws: AlphaVantageError.self) {
      try await api.realtimeBulkQuotes(symbols: (1 ... 101).map { "S\($0)" })
    }
  }
}
