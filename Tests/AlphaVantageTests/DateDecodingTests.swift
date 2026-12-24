//
//  DateDecodingTests.swift
//
//  Dates are parsed in the market's time zone (from the response metadata), not the device's.
//  Expectations are absolute instants, so these pass in any device time zone.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct DateDecodingTests {
  private func fixture(_ name: String) throws -> Data {
    try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
  }

  private func utc(_ string: String) throws -> Date {
    try #require(ISO8601DateFormatter().date(from: string))
  }

  @Test func globalQuoteLatestTradingDayIsADay() throws {
    let quote = try GlobalQuoteRequest(symbol: "IBM").responseDataTransformer(fixture("GlobalQuote"))
    #expect(quote.latestTradingDay == MarketDay("2023-11-17"))
  }

  // MARK: - MarketTimestamp

  @Test(arguments: ["2023-11-17", "2023-11-17 19:59", "2023-11-17 19:59:07", "2024-02-29 00:00:00"])
  func timestampRoundTripsItsText(text: String) throws {
    let timestamp = try #require(MarketTimestamp(text))
    #expect(timestamp.description == text)
    #expect(try JSONDecoder().decode(MarketTimestamp.self, from: JSONEncoder().encode(timestamp)) == timestamp)
  }

  @Test(arguments: ["17/11/2023", "2023-13-01", "2023-02-29", "", "2023-11-17T19:59:00Z", "2023-11-17 24:00", "2023-11-17 9:30",
                    "2023-11-17 19:60", "2023-11-17 19:59:60", " 2023-11-17", "2023-11-17 ", "2023-11-17 +1:30"])
  func invalidTimestampIsRejected(text: String) {
    #expect(MarketTimestamp(text) == nil)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(MarketTimestamp.self, from: Data("\"\(text)\"".utf8)) }
  }

  @Test func timestampsOrderByDayThenTime() throws {
    let values = try ["2023-11-17 09:30", "2023-11-16 23:59:59", "2023-11-17", "2023-11-17 09:30:01"].map { try #require(MarketTimestamp($0)) }
    #expect(values.sorted().map(\.description) == ["2023-11-16 23:59:59", "2023-11-17", "2023-11-17 09:30", "2023-11-17 09:30:01"])
  }

  @Test func timestampDateUsesTheGivenZone() throws {
    let eastern = try #require(TimeZone(identifier: "US/Eastern"))
    // 2023-11-17 is after the 2023-11-05 DST change, so US/Eastern is UTC-5.
    #expect(try #require(MarketTimestamp("2023-11-17")).date(in: eastern) == (try utc("2023-11-17T05:00:00Z")))
    #expect(try #require(MarketTimestamp("2023-11-17 19:59")).date(in: eastern) == (try utc("2023-11-18T00:59:00Z")))
  }

  @Test(arguments: [("US/Eastern", "US/Eastern"), ("US/Eastern Time", "US/Eastern"), ("UTC", "UTC")])
  func timeZoneNamesResolve(name: String, identifier: String) {
    #expect(MarketDate.timeZone(named: name) == TimeZone(identifier: identifier))
  }

  @Test(arguments: ["Not/AZone", "", "Eastern Time", "Time"])
  func unknownTimeZoneNamesDoNotFallBack(name: String) {
    #expect(MarketDate.timeZone(named: name) == nil)
  }
}
