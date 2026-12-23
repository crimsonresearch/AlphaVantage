//
//  TimeSeriesWeeklyAdjustedTests.swift
//
//  TIME_SERIES_WEEKLY_ADJUSTED request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=TIME_SERIES_WEEKLY_ADJUSTED&symbol=IBM&apikey=demo,
//  trimmed to the 60 most recent weeks plus the oldest (1999-11-12).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct TimeSeriesWeeklyAdjustedTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> TimeSeriesWeeklyAdjusted {
    let data = try Bundle.module.mockData(forResource: "TimeSeriesWeeklyAdjusted", withExtension: "json", subdirectory: "TestData")
    return try TimeSeriesWeeklyAdjustedRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test(arguments: ["IBM", "TSCO.LON"])
  func requestURL(symbol: String) throws {
    let items = try queryItems(TimeSeriesWeeklyAdjustedRequest(symbol: symbol).url)
    #expect(items == ["function": "TIME_SERIES_WEEKLY_ADJUSTED", "symbol": symbol])
  }

  @Test func decodesMetadata() throws {
    let metadata = try decodeFixture().metadata
    #expect(metadata.information == "Weekly Adjusted Prices and Volumes")
    #expect(metadata.symbol == "IBM")
    #expect(metadata.timeZone == TimeZone(identifier: "US/Eastern"))
    // 2026-11-20 at midnight US/Eastern (UTC-5).
    #expect(metadata.lastRefreshed == ISO8601DateFormatter().date(from: "2026-11-20T05:00:00Z"))
  }

  @Test func decodesBars() throws {
    let series = try decodeFixture()
    #expect(series.timeSeries.count == 61)
    let bar = try #require(series.timeSeries["2026-11-20"])
    #expect(bar.open == Decimal(string: "246.95"))
    #expect(bar.high == Decimal(string: "247.07"))
    #expect(bar.low == Decimal(string: "222.7437"))
    #expect(bar.close == Decimal(string: "224.44"))
    #expect(bar.adjustedClose == Decimal(string: "224.44"))
    #expect(bar.volume == 25914130)
    #expect(bar.dividendAmount == 0)
  }

  @Test func decodesDividendWeeks() throws {
    let series = try decodeFixture()
    let dividendWeeks = series.timeSeries.filter { $0.value.dividendAmount > 0 }.keys.sorted()
    #expect(dividendWeeks == ["1999-11-12", "2025-11-14", "2026-02-13", "2026-05-08", "2026-08-14", "2026-11-13"])
    let august = try #require(series.timeSeries["2026-08-14"])
    #expect(august.dividendAmount == Decimal(string: "1.69"))
    #expect(august.close == Decimal(string: "234.32"))
    #expect(august.adjustedClose == Decimal(string: "232.7117"))
  }

  @Test func oldestWeekIsSplitAdjusted() throws {
    let bar = try #require(decodeFixture().timeSeries["1999-11-12"])
    #expect(bar.close == Decimal(string: "95.87"))
    #expect(bar.adjustedClose == Decimal(string: "46.1188"))
    #expect(bar.dividendAmount == Decimal(string: "0.12"))
  }

  @Test(arguments: ["1. open", "5. adjusted close", "6. volume", "7. dividend amount"])
  func invalidNumberFailsDecoding(field: String) throws {
    var bar: [String: String] = [
      "1. open": "1", "2. high": "1", "3. low": "1", "4. close": "1", "5. adjusted close": "1",
      "6. volume": "1", "7. dividend amount": "0",
    ]
    bar[field] = "n/a"
    let data = try JSONEncoder().encode(bar)
    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(PeriodAdjustedQuote.self, from: data)
    }
  }

  @Test func clientFetchesSeries() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TimeSeriesWeeklyAdjusted", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let series = try await api.timeSeriesWeeklyAdjusted(symbol: "IBM")
    #expect(series.timeSeries.count == 61)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "TIME_SERIES_WEEKLY_ADJUSTED")
    #expect(items["symbol"] == "IBM")
    #expect(items["apikey"] == "demo")
  }
}
