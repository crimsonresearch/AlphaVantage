//
//  CongressTradesTests.swift
//
//  CONGRESS_TRADES request, decoding and client.
//  Fixtures (fetched 2026-11-23):
//    CongressTradesAAPL:    https://www.alphavantage.co/query?function=CONGRESS_TRADES&symbol=AAPL&apikey=demo
//                           732 trades (2026-11-16 back to 2014-02-10), trimmed to 18 in original order: the first 10,
//                           one of each irregular case (inferred ticker, senate, no bioguide ID, no amounts, OCR
//                           extraction, odd asset codes, OTHER, AMENDED, dependent child, top amount band) and the last.
//    CongressTradesS000510: ...&bioguide_id=S000510, full response (18 trades).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct CongressTradesTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decode(_ fixture: String) throws -> CongressTrades {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try CongressTradesRequest(symbol: "AAPL").responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func bySymbol() throws {
    #expect(try queryItems(CongressTradesRequest(symbol: "AAPL").url) == ["function": "CONGRESS_TRADES", "symbol": "AAPL"])
  }

  @Test func byPolitician() throws {
    #expect(try queryItems(CongressTradesRequest(bioguideID: "S000510").url) == ["function": "CONGRESS_TRADES", "bioguide_id": "S000510"])
  }

  @Test func byBoth() throws {
    #expect(try queryItems(CongressTradesRequest(symbol: " AAPL ", bioguideID: "S000510").url)
      == ["function": "CONGRESS_TRADES", "symbol": "AAPL", "bioguide_id": "S000510"])
  }

  @Test func needsSymbolOrPolitician() {
    #expect(throws: AlphaVantageError.self) { try CongressTradesRequest() }
    #expect(throws: AlphaVantageError.self) { try CongressTradesRequest(symbol: "  ") }
    #expect(throws: AlphaVantageError.self) { try CongressTradesRequest(symbol: "AAPL", bioguideID: "") }
  }

  // MARK: - Decoding

  @Test func decodesHeader() throws {
    let bySymbol = try decode("CongressTradesAAPL")
    #expect(bySymbol.symbol == "AAPL")
    #expect(bySymbol.bioguideID == nil)
    let byPolitician = try decode("CongressTradesS000510")
    #expect(byPolitician.symbol == nil)
    #expect(byPolitician.bioguideID == "S000510")
    #expect(byPolitician.trades.count == 18)
  }

  @Test func decodesHouseTrade() throws {
    let trade = try #require(decode("CongressTradesAAPL").trades.first)
    #expect(trade.chamber == .house)
    #expect(trade.politician == "Hon. Ed Case")
    #expect(trade.bioguideID == "C001055")
    #expect(trade.politicianCanonical == "Ed Case")
    #expect(trade.party == "D")
    #expect(trade.state == "HI")
    #expect(trade.stateDistrict == "HI01")
    #expect(trade.symbol == "AAPL")
    #expect(trade.tickerReported == "AAPL")
    #expect(trade.tickerSource == .reported)
    #expect(trade.assetName == "Apple Inc. - Common Stock (AAPL) [ST]")
    #expect(trade.assetTypeCode == "ST")
    #expect(trade.transactionType == .buy)
    #expect(trade.transactionDate == MarketDay("2026-11-16"))
    #expect(trade.notificationDate == MarketDay("2026-11-21"))
    #expect(trade.amountRange == Decimal(1001) ... Decimal(15000))
    #expect(trade.owner == .spouse)
    #expect(trade.filingStatus == "NEW")
    #expect(trade.filedDate == MarketDay("2026-11-21"))
    #expect(trade.extraction == nil)
  }

  @Test func decodesSenateTradeWithMissingFields() throws {
    let trade = try #require(decode("CongressTradesAAPL").trades.last)
    #expect(trade.chamber == .senate)
    #expect(trade.politician == "Sheldon Whitehouse")
    #expect(trade.stateDistrict == nil)
    #expect(trade.assetTypeCode == nil)
    #expect(trade.notificationDate == nil)
    #expect(trade.filingStatus == nil)
    #expect(trade.owner == .joint)
    #expect(trade.transactionType == .sell)
    #expect(trade.transactionDate == MarketDay("2014-02-10"))
  }

  @Test func decodesIrregularTrades() throws {
    let trades = try decode("CongressTradesAAPL").trades
    let inferred = try #require(trades.first { $0.tickerSource == .inferred })
    #expect(inferred.tickerReported == nil)
    let unknownMember = try #require(trades.first { $0.bioguideID == nil })
    #expect(unknownMember.politician == "Ashley Hinson Arenholz")
    #expect(unknownMember.party == nil && unknownMember.state == nil)
    #expect(trades.contains { $0.amountRange == nil && $0.amountMin == nil && $0.amountMax == nil })
    #expect(trades.contains { $0.amountRange == Decimal(5000001) ... Decimal(25000000) })
    #expect(Set(trades.compactMap(\.assetTypeCode)).isSuperset(of: ["ST", "Stock", "sT", "OP"]))
    #expect(trades.contains { $0.transactionType == .other })
    #expect(trades.contains { $0.filingStatus == "AMENDED" })
    #expect(trades.contains { $0.owner == .dependentChild })
  }

  @Test func decodesPaperFilingExtraction() throws {
    let trade = try #require(decode("CongressTradesAAPL").trades.first { $0.extraction != nil })
    let extraction = try #require(trade.extraction)
    #expect(extraction.method == "vision_ocr")
    #expect(extraction.confidence == "validated")
    #expect(!extraction.flags.isEmpty)
    #expect(extraction.sourcePage != nil && extraction.sourceRow != nil)
    #expect(extraction.artifactSHA256?.count == 64)
  }

  @Test(arguments: ["CongressTradesAAPL", "CongressTradesS000510"])
  func newestTransactionFirst(fixture: String) throws {
    let dates = try decode(fixture).trades.map(\.transactionDate)
    #expect(dates == dates.sorted(by: >))
  }

  @Test func amountsAreDecimal() throws {
    let trade = try #require(decode("CongressTradesAAPL").trades.first)
    let _: Decimal? = trade.amountMin
    let _: ClosedRange<Decimal>? = trade.amountRange
  }

  // MARK: - Strictness

  /// Computed, not stored: `[String: Any]` isn't `Sendable`.
  private static var fields: [String: Any] {
    [
      "chamber": "HOUSE", "politician": "Hon. Ed Case", "symbol": "AAPL", "ticker_source": "reported",
      "asset_name": "Apple Inc.", "transaction_type": "BUY", "transaction_date": "2026-11-16", "owner_code": "SELF",
      "filed_date": "2026-11-21", "amount_min": "1001.00", "amount_max": "15000.00",
    ]
  }

  private func decodeTrade(_ changes: [String: Any?]) throws -> CongressTrade {
    var fields = Self.fields
    for (key, value) in changes { fields[key] = value ?? NSNull() }
    return try JSONDecoder().decode(CongressTrade.self, from: JSONSerialization.data(withJSONObject: fields))
  }

  @Test func minimalTradeDecodes() throws {
    let trade = try decodeTrade([:])
    #expect(trade.owner == .member)
    #expect(trade.bioguideID == nil && trade.extraction == nil)
  }

  @Test(arguments: [("chamber", "SENATOR"), ("transaction_type", "Purchase"), ("owner_code", "self"),
                    ("ticker_source", "guessed"), ("transaction_date", "2026-02-30"), ("amount_min", "$1,001")])
  func malformedValuesFailDecoding(field: String, value: String) {
    #expect(throws: DecodingError.self) { try decodeTrade([field: value]) }
  }

  @Test func inconsistentAmountsFailDecoding() {
    #expect(throws: DecodingError.self) { try decodeTrade(["amount_max": nil]) }
    #expect(throws: DecodingError.self) { try decodeTrade(["amount_min": "50000.00", "amount_max": "15000.00"]) }
  }

  @Test func extractionDetailsWithoutMethodFailDecoding() {
    #expect(throws: DecodingError.self) { try decodeTrade(["source_page": 3]) }
  }

  @Test func roundTrips() throws {
    let trades = try decode("CongressTradesAAPL")
    #expect(try JSONDecoder().decode(CongressTrades.self, from: JSONEncoder().encode(trades)) == trades)
  }

  // MARK: - Client

  @Test func clientSendsPoliticianAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "CongressTradesS000510", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let result = try await api.congressTrades(bioguideID: "S000510")
    #expect(result.trades.allSatisfy { $0.politicianCanonical == "Adam Smith" })
    let items = queryItems(captured.withLock { $0 })
    #expect(items["bioguide_id"] == "S000510")
    #expect(items["symbol"] == nil)
    #expect(items["apikey"] == "demo")
  }
}
