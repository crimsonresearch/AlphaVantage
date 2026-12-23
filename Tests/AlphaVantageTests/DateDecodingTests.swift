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

  // 2023-11-17 is after the 2023-11-05 DST change, so US/Eastern is UTC-5.

  @Test func globalQuoteLatestTradingDayIsEasternMidnight() throws {
    let quote = try GlobalQuoteRequest(symbol: "IBM").responseDataTransformer(fixture("GlobalQuote"))
    #expect(try quote.latestTradingDay == utc("2023-11-17T05:00:00Z"))
  }

  @Test func dailyLastRefreshed() throws {
    let series = try TimeSeriesDailyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesDaily"))
    #expect(series.metadata.timeZone == TimeZone(identifier: "US/Eastern"))
    #expect(try series.metadata.lastRefreshed == utc("2023-11-17T05:00:00Z"))
  }

  @Test func weeklyLastRefreshed() throws {
    let series = try TimeSeriesWeeklyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesWeekly"))
    #expect(try series.metadata.lastRefreshed == utc("2023-11-17T05:00:00Z"))
  }

  @Test func monthlyLastRefreshed() throws {
    let series = try TimeSeriesMonthlyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesMonthly"))
    #expect(try series.metadata.lastRefreshed == utc("2023-11-17T05:00:00Z"))
  }

  @Test func dailyAdjustedLastRefreshed() throws {
    // 2026-11-20 is after the 2026-11-01 DST change.
    let series = try TimeSeriesDailyAdjustedRequest(symbol: "IBM").responseDataTransformer(fixture("TimeSeriesDailyAdjusted"))
    #expect(try series.metadata.lastRefreshed == utc("2026-11-20T05:00:00Z"))
  }

  @Test func intradayTimestampIsEastern() throws {
    // "2023-11-17 19:59:00" US/Eastern.
    let series = try TimeSeriesIntradayRequest<TimeSeriesIntraday1Min>(symbol: "AAPL", interval: .oneMinute)
      .responseDataTransformer(fixture("TimeSeriesIntraday1min"))
    #expect(try series.metadata.lastRefreshed == utc("2023-11-18T00:59:00Z"))
  }

  private func metadataJSON(lastRefreshed: String, timeZone: String) -> Data {
    Data("""
    {"1. Information": "Daily", "2. Symbol": "TSCO.LON", "3. Last Refreshed": "\(lastRefreshed)",
     "4. Output Size": "Compact", "5. Time Zone": "\(timeZone)"}
    """.utf8)
  }

  @Test func usesTimeZoneFromMetadata() throws {
    // London is on BST (UTC+1) on 2023-07-01.
    let metadata = try JSONDecoder().decode(TimeSeriesDaily.Metadata.self,
                                            from: metadataJSON(lastRefreshed: "2023-07-01", timeZone: "Europe/London"))
    #expect(metadata.timeZone == TimeZone(identifier: "Europe/London"))
    #expect(try metadata.lastRefreshed == utc("2023-06-30T23:00:00Z"))
  }

  @Test func unknownTimeZoneFallsBackToEastern() throws {
    let metadata = try JSONDecoder().decode(TimeSeriesDaily.Metadata.self,
                                            from: metadataJSON(lastRefreshed: "2023-11-17", timeZone: "Not/AZone"))
    #expect(metadata.timeZone == MarketDate.defaultTimeZone)
    #expect(try metadata.lastRefreshed == utc("2023-11-17T05:00:00Z"))
  }

  @Test(arguments: ["17/11/2023", "2023-13-01", "", "2023-11-17T19:59:00Z"])
  func invalidDateFailsDecoding(value: String) {
    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(TimeSeriesDaily.Metadata.self, from: metadataJSON(lastRefreshed: value, timeZone: "US/Eastern"))
    }
  }
}
