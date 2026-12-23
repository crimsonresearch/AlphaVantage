//
//  StockTimeSeriesTests.swift
//
//  TIME_SERIES_INTRADAY, _DAILY, _WEEKLY, _MONTHLY and the adjusted variants, decoded into StockTimeSeries and
//  AdjustedStockTimeSeries.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct StockTimeSeriesTests {
  private static func fixture(_ name: String) throws -> Data {
    try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
  }

  private static func timestamp(_ string: String) throws -> MarketTimestamp {
    try #require(MarketTimestamp(string))
  }

  /// One fixture: how to decode it and what it holds.
  struct Case: Sendable, CustomTestStringConvertible {
    let fixture: String
    let decode: @Sendable (Data) throws -> StockTimeSeries
    let symbol: String
    let interval: IntradayInterval?
    let outputSize: OutputSize?
    let count: Int
    let first: String
    let ohlcv: [String]
    let last: String

    var testDescription: String {
      fixture
    }
  }

  static let cases: [Case] = [
    Case(fixture: "TimeSeriesDaily", decode: { try TimeSeriesDailyRequest(symbol: "AAPL").responseDataTransformer($0) },
         symbol: "AAPL", interval: nil, outputSize: .compact, count: 100, first: "2023-11-17",
         ohlcv: ["190.25", "190.38", "188.57", "189.69", "50941404"], last: "2023-06-29"),
    Case(fixture: "TimeSeriesWeekly", decode: { try TimeSeriesWeeklyRequest(symbol: "AAPL").responseDataTransformer($0) },
         symbol: "AAPL", interval: nil, outputSize: nil, count: 1254, first: "2023-11-17",
         ohlcv: ["185.82", "190.96", "184.21", "189.69", "262880715"], last: "1999-11-12"),
    Case(fixture: "TimeSeriesMonthly", decode: { try TimeSeriesMonthlyRequest(symbol: "AAPL").responseDataTransformer($0) },
         symbol: "AAPL", interval: nil, outputSize: nil, count: 288, first: "2023-11-17",
         ohlcv: ["171", "190.96", "170.12", "189.69", "780632639"], last: "1999-12-31"),
    Case(fixture: "TimeSeriesMonthlyIBM", decode: { try TimeSeriesMonthlyRequest(symbol: "IBM").responseDataTransformer($0) },
         symbol: "IBM", interval: nil, outputSize: nil, count: 324, first: "2026-11-20",
         ohlcv: ["258.12", "259.87", "222.7437", "224.44", "64107650"], last: "1999-12-31"),
  ] + [
    (IntradayInterval.oneMinute, "TimeSeriesIntraday1min", "2023-11-17 19:59:00", ["189.74", "189.755", "189.69", "189.69", "335"],
     "2023-11-17 18:19:00"),
    (.fiveMinutes, "TimeSeriesIntraday5min", "2023-11-17 19:55:00", ["189.78", "189.78", "189.69", "189.69", "1536"],
     "2023-11-17 11:40:00"),
    (.fifteenMinutes, "TimeSeriesIntraday15min", "2023-11-17 19:45:00", ["189.85", "189.85", "189.69", "189.69", "6147"],
     "2023-11-16 11:00:00"),
    (.thirtyMinutes, "TimeSeriesIntraday30min", "2023-11-17 19:30:00", ["189.89", "189.9", "189.69", "189.69", "8154"],
     "2023-11-14 18:00:00"),
    (.oneHour, "TimeSeriesIntraday60min", "2023-11-17 19:00:00", ["189.96", "189.96", "189.69", "189.69", "12229"],
     "2023-11-09 16:00:00"),
  ].map { interval, fixture, first, ohlcv, last in
    Case(fixture: fixture, decode: { try TimeSeriesIntradayRequest(symbol: "AAPL", interval: interval).responseDataTransformer($0) },
         symbol: "AAPL", interval: interval, outputSize: .compact, count: 100, first: first, ohlcv: ohlcv, last: last)
  }

  @Test(arguments: cases)
  func decodesFixture(testCase: Case) throws {
    let series = try testCase.decode(Self.fixture(testCase.fixture))
    #expect(series.symbol == testCase.symbol)
    #expect(series.interval == testCase.interval)
    #expect(series.outputSize == testCase.outputSize)
    #expect(series.timeZone == TimeZone(identifier: "US/Eastern"))
    #expect(try series.lastRefreshed == Self.timestamp(testCase.first))
    #expect(series.bars.count == testCase.count)
    let bar = try #require(series.bars.first)
    #expect(try bar.timestamp == Self.timestamp(testCase.first))
    #expect([bar.open, bar.high, bar.low, bar.close] == testCase.ohlcv.prefix(4).compactMap { Decimal(string: $0) })
    #expect(bar.volume == Int64(testCase.ohlcv[4]))
    #expect(try series.bars.last?.timestamp == Self.timestamp(testCase.last))
    #expect(series.bars.map(\.timestamp) == series.bars.map(\.timestamp).sorted(by: >))
    #expect(series.bars.allSatisfy { $0.low <= min($0.open, $0.close) && max($0.open, $0.close) <= $0.high })
    #expect(try JSONDecoder().decode(StockTimeSeries.self, from: JSONEncoder().encode(series)) == series)
  }

  @Test func ibmMonthlyHistoryKeepsItsValues() throws {
    let series = try TimeSeriesMonthlyRequest(symbol: "IBM").responseDataTransformer(Self.fixture("TimeSeriesMonthlyIBM"))
    let october2008 = try #require(series.bars.first { $0.timestamp.day == MarketDay("2008-10-31") })
    #expect(october2008.close == Decimal(string: "92.97"))
    #expect(october2008.volume == 314_972_000)
    #expect(series.bars.last?.open == Decimal(string: "102.56"))
    #expect(series.bars.last?.volume == 158_626_300)
  }

  @Test func intradayTimesAreInTheSeriesTimeZone() throws {
    // 19:59 US/Eastern on 2023-11-17 (after the DST change, UTC-5) is 00:59 UTC the next day.
    let series = try TimeSeriesIntradayRequest(symbol: "AAPL", interval: .oneMinute)
      .responseDataTransformer(Self.fixture("TimeSeriesIntraday1min"))
    #expect(series.lastRefreshed.date(in: series.timeZone) == ISO8601DateFormatter().date(from: "2023-11-18T00:59:00Z"))
    #expect(series.lastRefreshed.hasTime)
  }

  @Test func intradayRejectsAnotherIntervalsSeries() throws {
    // A 5min response read as 1min has no "Time Series (1min)" object.
    #expect(throws: DecodingError.self) {
      try TimeSeriesIntradayRequest(symbol: "AAPL", interval: .oneMinute).responseDataTransformer(Self.fixture("TimeSeriesIntraday5min"))
    }
  }

  // MARK: - Adjusted

  @Test func decodesDailyAdjusted() throws {
    let series = try TimeSeriesDailyAdjustedRequest(symbol: "IBM").responseDataTransformer(Self.fixture("TimeSeriesDailyAdjusted"))
    #expect(series.symbol == "IBM")
    #expect(series.outputSize == .compact)
    #expect(series.bars.count == 100)
    let bar = try #require(series.bars.first)
    #expect(try bar.timestamp == Self.timestamp("2026-11-20"))
    #expect(bar.open == Decimal(string: "224.595"))
    #expect(bar.adjustedClose == Decimal(string: "224.44"))
    #expect(bar.volume == 7_835_748)
    #expect(bar.dividendAmount == 0)
    #expect(bar.splitCoefficient == 1)
    #expect(series.bars.allSatisfy { $0.splitCoefficient != nil })
    #expect(try series.bars.last?.timestamp == Self.timestamp("2026-07-02"))
    #expect(try JSONDecoder().decode(AdjustedStockTimeSeries.self, from: JSONEncoder().encode(series)) == series)
  }

  @Test(arguments: [
    ("TimeSeriesWeeklyAdjusted", 61, "246.95", "0", "1999-11-12"),
    ("TimeSeriesMonthlyAdjusted", 324, "258.12", "1.69", "1999-12-31"),
  ])
  func decodesWeeklyAndMonthlyAdjusted(fixture: String, count: Int, open: String, dividend: String, last: String) throws {
    let data = try Self.fixture(fixture)
    let series = fixture.contains("Weekly")
      ? try TimeSeriesWeeklyAdjustedRequest(symbol: "IBM").responseDataTransformer(data)
      : try TimeSeriesMonthlyAdjustedRequest(symbol: "IBM").responseDataTransformer(data)
    #expect(series.outputSize == nil)
    #expect(series.bars.count == count)
    let bar = try #require(series.bars.first)
    #expect(try bar.timestamp == Self.timestamp("2026-11-20"))
    #expect(bar.open == Decimal(string: open))
    #expect(bar.dividendAmount == Decimal(string: dividend))
    #expect(series.bars.allSatisfy { $0.splitCoefficient == nil })
    #expect(try series.bars.last?.timestamp == Self.timestamp(last))
  }

  // MARK: - Malformed responses

  private static func body(meta: [String: String]? = nil, key: String = "Time Series (Daily)",
                           bar: [String: String] = ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5",
                                                    "5. volume": "100"],
                           timestamp: String = "2026-12-22") throws -> Data
  {
    let meta = meta ?? ["1. Information": "Daily", "2. Symbol": "IBM", "3. Last Refreshed": "2026-12-22", "4. Output Size": "Compact",
                        "5. Time Zone": "US/Eastern"]
    return try JSONSerialization.data(withJSONObject: ["Meta Data": meta, key: [timestamp: bar]])
  }

  private static func decodeDaily(_ data: Data) throws -> StockTimeSeries {
    try TimeSeriesDailyRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test func wellFormedBodyDecodes() throws {
    let series = try Self.decodeDaily(Self.body())
    #expect(series.bars.first?.volume == 100)
  }

  @Test(arguments: ["Not/AZone", "", "Eastern"])
  func unknownTimeZoneFails(zone: String) throws {
    let data = try Self.body(meta: ["1. Information": "Daily", "2. Symbol": "IBM", "3. Last Refreshed": "2026-12-22",
                                    "5. Time Zone": zone])
    #expect(throws: DecodingError.self) { try Self.decodeDaily(data) }
  }

  @Test(arguments: [("5. volume", "10.5"), ("5. volume", "-1"), ("5. volume", "1e6"), ("1. open", "1.2.3"), ("4. close", "")])
  func badNumbersFail(field: String, value: String) throws {
    var bar = ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5", "5. volume": "100"]
    bar[field] = value
    let data = try Self.body(bar: bar)
    #expect(throws: DecodingError.self) { try Self.decodeDaily(data) }
  }

  @Test(arguments: ["2026-02-30", "17/11/2023", "2023-11-17T19:59:00Z", "2026-12-22 24:00"])
  func badTimestampsFail(timestamp: String) throws {
    let data = try Self.body(timestamp: timestamp)
    #expect(throws: DecodingError.self) { try Self.decodeDaily(data) }
  }

  @Test func missingOrExtraFieldsFail() throws {
    let missing = try Self.body(bar: ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5"])
    #expect(throws: DecodingError.self) { try Self.decodeDaily(missing) }
    let extra = try Self.body(bar: ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5", "5. volume": "1",
                                    "6. split": "1"])
    #expect(throws: DecodingError.self) { try Self.decodeDaily(extra) }
  }

  @Test func usesTimeZoneFromMetadata() throws {
    // London is on BST (UTC+1) on 2023-07-01.
    let data = try Self.body(meta: ["1. Information": "Daily", "2. Symbol": "TSCO.LON", "3. Last Refreshed": "2023-07-01",
                                    "5. Time Zone": "Europe/London"], timestamp: "2023-07-01")
    let series = try Self.decodeDaily(data)
    #expect(series.timeZone == TimeZone(identifier: "Europe/London"))
    #expect(series.lastRefreshed.date(in: series.timeZone) == ISO8601DateFormatter().date(from: "2023-06-30T23:00:00Z"))
  }

  // MARK: - Client

  @Test func clientReturnsStockTimeSeries() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TimeSeriesIntraday5min", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let series = try await AlphaVantage.mocked(testIdentifier: identifier).timeSeriesIntraday(symbol: "AAPL", interval: .fiveMinutes)
    #expect(series.interval == .fiveMinutes)
    #expect(captured.withLock { $0 }?.query == "function=TIME_SERIES_INTRADAY&symbol=AAPL&interval=5min&apikey=demo")
  }
}
