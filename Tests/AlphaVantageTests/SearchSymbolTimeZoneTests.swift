//
//  SearchSymbolTimeZoneTests.swift
//
//  `SearchSymbol.timeZone` is decoded from Alpha Vantage's `UTC±hh` offsets.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct SearchSymbolTimeZoneTests {
  /// Offsets in seconds east of UTC.
  private static let offsets: [(String, Int)] = [
    ("UTC-05", -18000), ("UTC-04", -14400), ("UTC+01", 3600), ("UTC+00", 0), ("UTC", 0),
    ("UTC+5.5", 19800), ("UTC+05:30", 19800), ("UTC+5.75", 20700),
    ("UTC-9.5", -34200), ("GMT+8", 28800), ("utc+09", 32400), (" UTC+02 ", 7200),
  ]

  @Test(arguments: offsets)
  func parsesOffsets(value: String, seconds: Int) throws {
    let zone = try #require(MarketDate.timeZone(fromOffset: value))
    #expect(zone.secondsFromGMT() == seconds)
  }

  @Test func acceptsNamedZones() {
    #expect(MarketDate.timeZone(fromOffset: "US/Eastern") == TimeZone(identifier: "US/Eastern"))
    #expect(MarketDate.timeZone(fromOffset: "Europe/London") == TimeZone(identifier: "Europe/London"))
  }

  @Test(arguments: ["", "UTC+", "UTC+15", "UTC+05:60", "UTC*05", "five", "UTC-05 EST"])
  func rejectsInvalidValues(value: String) {
    #expect(MarketDate.timeZone(fromOffset: value) == nil)
  }

  @Test func fixtureTimeZonesDecode() throws {
    let data = try Bundle.module.mockData(forResource: "SymbolSearch", withExtension: "json", subdirectory: "TestData")
    let matches = try SymbolSearchRequest(query: "tencent").responseDataTransformer(data)
    let offsets = Set(matches.map { $0.timeZone.secondsFromGMT() })
    #expect(offsets == [-5 * 3600, 0, 3600])
  }

  @Test func timeZoneDoesNotDependOnDevice() throws {
    let data = try Bundle.module.mockData(forResource: "SymbolSearch", withExtension: "json", subdirectory: "TestData")
    let match = try #require(SymbolSearchRequest(query: "tencent").responseDataTransformer(data).first { $0.symbol == "TCEHY" })
    #expect(match.timeZone.secondsFromGMT() == -5 * 3600)
  }

  @Test func invalidTimeZoneFailsDecoding() {
    let json = Data("""
    {"1. symbol": "X", "2. name": "X", "3. type": "Equity", "4. region": "United States", "5. marketOpen": "09:30",
     "6. marketClose": "16:00", "7. timezone": "Mars/Olympus", "8. currency": "USD", "9. matchScore": "1.0"}
    """.utf8)
    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(SearchSymbol.self, from: json)
    }
  }
}
