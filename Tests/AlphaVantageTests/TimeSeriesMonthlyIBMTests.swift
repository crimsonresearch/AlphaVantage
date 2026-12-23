//
//  TimeSeriesMonthlyIBMTests.swift
//
//  Decodes a current, full-history TIME_SERIES_MONTHLY response.
//  Fixture: https://www.alphavantage.co/query?function=TIME_SERIES_MONTHLY&symbol=IBM&apikey=demo (2026-11-20).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct TimeSeriesMonthlyIBMTests {
  private func decodeFixture() throws -> TimeSeriesMonthly {
    let data = try Bundle.module.mockData(forResource: "TimeSeriesMonthlyIBM", withExtension: "json", subdirectory: "TestData")
    return try TimeSeriesMonthlyRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test func decodesMetadata() throws {
    let metadata = try decodeFixture().metadata
    #expect(metadata.information == "Monthly Prices (open, high, low, close) and Volumes")
    #expect(metadata.symbol == "IBM")
    #expect(metadata.timeZone == TimeZone(identifier: "US/Eastern"))
    #expect(metadata.lastRefreshed == ISO8601DateFormatter().date(from: "2026-11-20T05:00:00Z"))
  }

  @Test func decodesFullHistory() throws {
    let series = try decodeFixture()
    #expect(series.timeSeries.count == 324)
    let months = series.timeSeries.keys.sorted()
    #expect(months.first == "1999-12-31")
    #expect(months.last == "2026-11-20")
  }

  @Test func decodesBars() throws {
    let series = try decodeFixture()
    let latest = try #require(series.timeSeries["2026-11-20"])
    #expect(latest.open == Decimal(string: "258.12"))
    #expect(latest.high == Decimal(string: "259.87"))
    #expect(latest.low == Decimal(string: "222.7437"))
    #expect(latest.close == Decimal(string: "224.44"))
    #expect(latest.volume == 64107650)

    let october2008 = try #require(series.timeSeries["2008-10-31"])
    #expect(october2008.close == Decimal(string: "92.97"))
    #expect(october2008.volume == 314972000)

    let oldest = try #require(series.timeSeries["1999-12-31"])
    #expect(oldest.open == Decimal(string: "102.56"))
    #expect(oldest.volume == 158626300)
  }

  @Test func barsAreInternallyConsistent() throws {
    for (month, bar) in try decodeFixture().timeSeries {
      #expect(bar.low <= bar.open && bar.open <= bar.high, "\(month): open outside low...high")
      #expect(bar.low <= bar.close && bar.close <= bar.high, "\(month): close outside low...high")
      #expect(bar.volume > 0, "\(month): no volume")
    }
  }
}
