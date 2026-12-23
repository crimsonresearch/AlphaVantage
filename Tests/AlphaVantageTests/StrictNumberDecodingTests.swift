//
//  StrictNumberDecodingTests.swift
//
//  Number fields must be entirely numeric. `Decimal(string:)` alone accepts "12abc" as 12 and "1.2.3" as 1.2,
//  and the models used to turn anything unparseable into 0.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct StrictNumberDecodingTests {
  // MARK: - Parser

  private static let valid: [(String, String)] = [
    ("224.4400", "224.44"), ("-0.17", "-0.17"), ("+3", "3"), ("0", "0"), (".5", "0.5"), ("5.", "5"),
    ("0.0000", "0"), ("1234567890123", "1234567890123"),
  ]

  @Test(arguments: valid)
  func acceptsPlainDecimals(input: String, expected: String) {
    #expect(NumberString.decimal(input) == Decimal(string: expected))
  }

  @Test(arguments: ["12abc", "1.2.3", "12.5%", "1e3", " 5", "5 ", "", "-", ".", "n/a", "None", "1,000", "١٢"])
  func rejectsAnythingElse(input: String) {
    #expect(NumberString.decimal(input) == nil)
  }

  @Test func percentageRequiresSuffix() {
    #expect(NumberString.percentagePoints("0.2501%") == Decimal(string: "0.2501"))
    #expect(NumberString.percentagePoints("-99.9005%") == Decimal(string: "-99.9005"))
    #expect(NumberString.percentagePoints("0.2501") == nil)
    #expect(NumberString.percentagePoints("%") == nil)
    #expect(NumberString.percentagePoints("1%%") == nil)
  }

  // MARK: - Models

  private func json(_ fields: [String: String]) throws -> Data {
    try JSONEncoder().encode(fields)
  }

  private static let quoteFields: [String: String] = [
    "01. symbol": "IBM", "02. open": "1", "03. high": "1", "04. low": "1", "05. price": "1", "06. volume": "1",
    "07. latest trading day": "2026-11-20", "08. previous close": "1", "09. change": "0", "10. change percent": "0.0000%",
  ]

  @Test(arguments: ["02. open", "05. price", "06. volume", "08. previous close", "09. change", "10. change percent"])
  func globalQuoteRejectsBadNumbers(field: String) throws {
    var fields = Self.quoteFields
    fields[field] = "12abc"
    let data = try json(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(GlobalQuote.self, from: data) }
  }

  @Test func globalQuoteRejectsPercentWithoutSuffix() throws {
    var fields = Self.quoteFields
    fields["10. change percent"] = "0.2501"
    let data = try json(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(GlobalQuote.self, from: data) }
  }

  @Test func globalQuoteChangePercentIsFraction() throws {
    var fields = Self.quoteFields
    fields["10. change percent"] = "0.2501%"
    let quote = try JSONDecoder().decode(GlobalQuote.self, from: json(fields))
    #expect(quote.changePercent == 0.002501)
  }

  @Test(arguments: ["1. open", "4. close", "5. volume"])
  func intradayQuoteRejectsBadNumbers(field: String) throws {
    var fields = ["1. open": "1", "2. high": "1", "3. low": "1", "4. close": "1", "5. volume": "1"]
    fields[field] = "1.2.3"
    let data = try json(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(IntradayQuote.self, from: data) }
  }

  @Test func intradayQuoteRejectsFractionalVolume() throws {
    let data = try json(["1. open": "1", "2. high": "1", "3. low": "1", "4. close": "1", "5. volume": "10.5"])
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(IntradayQuote.self, from: data) }
  }

  @Test(arguments: [("price", "n/a"), ("change_amount", "12abc"), ("change_percentage", "201.3333"), ("volume", "1e6")])
  func topMoverRejectsBadNumbers(field: String, value: String) throws {
    var fields = ["ticker": "X", "price": "1", "change_amount": "0", "change_percentage": "0%", "volume": "1"]
    fields[field] = value
    let data = try json(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(TopGainersLosers.Ticker.self, from: data) }
  }

  @Test func topMoverChangePercentageIsPercentagePoints() throws {
    let data = try json(["ticker": "X", "price": "1", "change_amount": "0", "change_percentage": "201.3333%", "volume": "1"])
    let mover = try JSONDecoder().decode(TopGainersLosers.Ticker.self, from: data)
    #expect(mover.changePercentage == 201.3333)
  }

  @Test func searchSymbolMatchScoreIsStrict() throws {
    var fields = [
      "1. symbol": "X", "2. name": "X", "3. type": "Equity", "4. region": "United States", "5. marketOpen": "09:30",
      "6. marketClose": "16:00", "7. timezone": "UTC-04", "8. currency": "USD", "9. matchScore": "0.4516",
    ]
    #expect(try JSONDecoder().decode(SearchSymbol.self, from: json(fields)).matchScore == 0.4516)
    fields["9. matchScore"] = "high"
    let data = try json(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(SearchSymbol.self, from: data) }
  }

  @Test(arguments: ["TopGainersLosers", "SymbolSearch", "Symbols", "GlobalQuote", "GlobalQuoteIBM", "GlobalQuoteSHZ"])
  func realFixturesStillDecode(fixture: String) throws {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    switch fixture {
    case "TopGainersLosers": _ = try JSONDecoder().decode(TopGainersLosers.self, from: data)
    case "SymbolSearch": _ = try SymbolSearchRequest(query: "x").responseDataTransformer(data)
    case "Symbols": _ = try JSONDecoder().decode([SearchSymbol].self, from: data)
    default: _ = try GlobalQuoteRequest(symbol: "x").responseDataTransformer(data)
    }
  }

  // MARK: - Type rule

  /// Currency values are `Decimal`; percentages and scores are `Double`. Changing a type fails to compile here.
  @Test func currencyIsDecimalAndPercentagesAreDouble() throws {
    let quote = try GlobalQuoteRequest(symbol: "IBM").responseDataTransformer(
      Bundle.module.mockData(forResource: "GlobalQuoteIBM", withExtension: "json", subdirectory: "TestData")
    )
    let _: [Decimal] = [quote.open, quote.high, quote.low, quote.price, quote.previousClose, quote.change]
    let _: Double = quote.changePercent

    let movers = try JSONDecoder().decode(TopGainersLosers.self, from:
      Bundle.module.mockData(forResource: "TopGainersLosers", withExtension: "json", subdirectory: "TestData"))
    let mover = try #require(movers.gainers.first)
    let _: [Decimal] = [mover.price, mover.changeAmount]
    let _: Double = mover.changePercentage
    #expect(mover.changePercentage == 201.3333)

    let bar = IntradayQuote(open: 1, high: 1, low: 1, close: 1, volume: 1)
    let _: [Decimal] = [bar.open, bar.high, bar.low, bar.close]
    let adjusted = PeriodAdjustedQuote(open: 1, high: 1, low: 1, close: 1, adjustedClose: 1, volume: 1, dividendAmount: 0)
    let _: [Decimal] = [adjusted.adjustedClose, adjusted.dividendAmount]
    let daily = DailyAdjustedQuote(open: 1, high: 1, low: 1, close: 1, adjustedClose: 1, volume: 1, dividendAmount: 0,
                                   splitCoefficient: 1)
    let _: [Decimal] = [daily.adjustedClose, daily.dividendAmount]

    let match = try #require(SymbolSearchRequest(query: "x").responseDataTransformer(
      Bundle.module.mockData(forResource: "SymbolSearch", withExtension: "json", subdirectory: "TestData")
    ).first)
    let _: Double = match.matchScore
  }
}
