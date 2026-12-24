//
//  StockTimeSeries.swift
//
//  TIME_SERIES_INTRADAY, _DAILY, _WEEKLY and _MONTHLY, and their adjusted variants, share one shape: `Meta Data` and
//  one series object keyed by timestamp. These models read all of them, with the bars sorted latest first.
//

import Foundation

/// Open, high, low, close and volume of an equity over time, from `TIME_SERIES_INTRADAY`, `TIME_SERIES_DAILY`,
/// `TIME_SERIES_WEEKLY` or `TIME_SERIES_MONTHLY`.
public struct StockTimeSeries: Codable, Hashable, Sendable {
  /// Alpha Vantage's description, for example `Daily Prices (open, high, low, close) and Volumes`.
  public let information: String
  /// The equity, for example `IBM`.
  public let symbol: String
  /// The latest bar's timestamp, in ``timeZone``.
  public let lastRefreshed: MarketTimestamp
  /// The intraday interval; `nil` for daily, weekly and monthly series.
  public let interval: IntradayInterval?
  /// The output size; sent for intraday and daily series only.
  public let outputSize: OutputSize?
  /// The time zone of the timestamps, usually `US/Eastern`.
  public let timeZone: TimeZone
  /// The bars, latest first.
  public let bars: [StockBar]

  /// Creates a series.
  ///
  /// - Parameters:
  ///   - information: Alpha Vantage's description.
  ///   - symbol: The equity.
  ///   - lastRefreshed: The latest bar's timestamp.
  ///   - interval: The intraday interval.
  ///   - outputSize: The output size.
  ///   - timeZone: The time zone of the timestamps.
  ///   - bars: The bars, latest first.
  public init(information: String, symbol: String, lastRefreshed: MarketTimestamp, interval: IntradayInterval?,
              outputSize: OutputSize?, timeZone: TimeZone, bars: [StockBar])
  {
    self.information = information
    self.symbol = symbol
    self.lastRefreshed = lastRefreshed
    self.interval = interval
    self.outputSize = outputSize
    self.timeZone = timeZone
    self.bars = bars
  }

  /// Reads Alpha Vantage's response.
  ///
  /// - Parameters:
  ///   - data: The response body.
  ///   - seriesKey: The series object's key, for example `Time Series (Daily)`.
  /// - Throws: `DecodingError` for missing or unknown metadata, a missing series, or a malformed timestamp, price or
  ///   volume.
  static func decode(from data: Data, seriesKey: String) throws -> StockTimeSeries {
    var series = try NumberedTimeSeries(data: data, seriesPrefix: seriesKey, fields: StockBar.fields)
    let metadata = try StockSeriesMetadata(&series)
    let bars = try series.rows.map { row in
      try StockBar(timestamp: row.timestamp, open: row.decimal("open"), high: row.decimal("high"), low: row.decimal("low"),
                   close: row.decimal("close"), volume: row.volume("volume"))
    }
    return StockTimeSeries(information: metadata.information, symbol: metadata.symbol, lastRefreshed: metadata.lastRefreshed,
                           interval: metadata.interval, outputSize: metadata.outputSize, timeZone: metadata.timeZone, bars: bars)
  }
}

/// One bar of a ``StockTimeSeries``.
public struct StockBar: Codable, Hashable, Sendable {
  /// A day, or a day and time for intraday series, in the series' time zone. Weekly and monthly bars are dated by
  /// their last trading day.
  public let timestamp: MarketTimestamp
  /// Opening price.
  public let open: Decimal
  /// Highest price.
  public let high: Decimal
  /// Lowest price.
  public let low: Decimal
  /// Closing price.
  public let close: Decimal
  /// Shares traded.
  public let volume: Int64

  static let fields: Set<String> = ["open", "high", "low", "close", "volume"]

  /// Creates a bar.
  ///
  /// - Parameters:
  ///   - timestamp: The bar's timestamp.
  ///   - open: Opening price.
  ///   - high: Highest price.
  ///   - low: Lowest price.
  ///   - close: Closing price.
  ///   - volume: Shares traded.
  public init(timestamp: MarketTimestamp, open: Decimal, high: Decimal, low: Decimal, close: Decimal, volume: Int64) {
    self.timestamp = timestamp
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.volume = volume
  }
}

/// Prices adjusted for splits and dividends, from `TIME_SERIES_DAILY_ADJUSTED`, `TIME_SERIES_WEEKLY_ADJUSTED` or
/// `TIME_SERIES_MONTHLY_ADJUSTED`.
public struct AdjustedStockTimeSeries: Codable, Hashable, Sendable {
  /// Alpha Vantage's description, for example `Daily Time Series with Splits and Dividend Events`.
  public let information: String
  /// The equity, for example `IBM`.
  public let symbol: String
  /// The latest bar's timestamp, in ``timeZone``.
  public let lastRefreshed: MarketTimestamp
  /// The output size; sent for daily series only.
  public let outputSize: OutputSize?
  /// The time zone of the timestamps, usually `US/Eastern`.
  public let timeZone: TimeZone
  /// The bars, latest first.
  public let bars: [AdjustedStockBar]

  /// Creates a series.
  ///
  /// - Parameters:
  ///   - information: Alpha Vantage's description.
  ///   - symbol: The equity.
  ///   - lastRefreshed: The latest bar's timestamp.
  ///   - outputSize: The output size.
  ///   - timeZone: The time zone of the timestamps.
  ///   - bars: The bars, latest first.
  public init(information: String, symbol: String, lastRefreshed: MarketTimestamp, outputSize: OutputSize?,
              timeZone: TimeZone, bars: [AdjustedStockBar])
  {
    self.information = information
    self.symbol = symbol
    self.lastRefreshed = lastRefreshed
    self.outputSize = outputSize
    self.timeZone = timeZone
    self.bars = bars
  }

  /// Reads Alpha Vantage's response.
  ///
  /// - Parameters:
  ///   - data: The response body.
  ///   - seriesKey: The series object's key, for example `Weekly Adjusted Time Series`.
  ///   - hasSplitCoefficient: Whether bars carry `split coefficient`, as daily bars do.
  /// - Throws: `DecodingError` for missing or unknown metadata, a missing series, or a malformed timestamp, price or
  ///   volume.
  static func decode(from data: Data, seriesKey: String, hasSplitCoefficient: Bool) throws -> AdjustedStockTimeSeries {
    var fields = AdjustedStockBar.fields
    if hasSplitCoefficient {
      fields.insert("split coefficient")
    }
    var series = try NumberedTimeSeries(data: data, seriesPrefix: seriesKey, fields: fields)
    let metadata = try StockSeriesMetadata(&series)
    let bars = try series.rows.map { row in
      try AdjustedStockBar(timestamp: row.timestamp, open: row.decimal("open"), high: row.decimal("high"),
                           low: row.decimal("low"), close: row.decimal("close"),
                           adjustedClose: row.decimal("adjusted close"), volume: row.volume("volume"),
                           dividendAmount: row.decimal("dividend amount"),
                           splitCoefficient: hasSplitCoefficient ? row.decimal("split coefficient") : nil)
    }
    return AdjustedStockTimeSeries(information: metadata.information, symbol: metadata.symbol,
                                   lastRefreshed: metadata.lastRefreshed, outputSize: metadata.outputSize,
                                   timeZone: metadata.timeZone, bars: bars)
  }
}

/// One bar of an ``AdjustedStockTimeSeries``.
public struct AdjustedStockBar: Codable, Hashable, Sendable {
  /// The trading day; weekly and monthly bars are dated by their last trading day.
  public let timestamp: MarketTimestamp
  /// Opening price.
  public let open: Decimal
  /// Highest price.
  public let high: Decimal
  /// Lowest price.
  public let low: Decimal
  /// Closing price.
  public let close: Decimal
  /// Closing price adjusted for splits and dividends.
  public let adjustedClose: Decimal
  /// Shares traded.
  public let volume: Int64
  /// Dividend paid in the period; `0` when none.
  public let dividendAmount: Decimal
  /// Split ratio on the day (`1` when none); `nil` for weekly and monthly bars, which Alpha Vantage sends without it.
  public let splitCoefficient: Decimal?

  static let fields: Set<String> = ["open", "high", "low", "close", "adjusted close", "volume", "dividend amount"]

  /// Creates a bar.
  ///
  /// - Parameters:
  ///   - timestamp: The bar's trading day.
  ///   - open: Opening price.
  ///   - high: Highest price.
  ///   - low: Lowest price.
  ///   - close: Closing price.
  ///   - adjustedClose: Adjusted closing price.
  ///   - volume: Shares traded.
  ///   - dividendAmount: Dividend paid in the period.
  ///   - splitCoefficient: Split ratio on the day; `nil` for weekly and monthly bars.
  public init(timestamp: MarketTimestamp, open: Decimal, high: Decimal, low: Decimal, close: Decimal, adjustedClose: Decimal,
              volume: Int64, dividendAmount: Decimal, splitCoefficient: Decimal?)
  {
    self.timestamp = timestamp
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.adjustedClose = adjustedClose
    self.volume = volume
    self.dividendAmount = dividendAmount
    self.splitCoefficient = splitCoefficient
  }
}

/// The metadata every stock series sends.
private struct StockSeriesMetadata {
  let information: String
  let symbol: String
  let lastRefreshed: MarketTimestamp
  let interval: IntradayInterval?
  let outputSize: OutputSize?
  let timeZone: TimeZone

  init(_ series: inout NumberedTimeSeries) throws {
    self.information = try series.take("Information")
    self.symbol = try series.take("Symbol")
    self.lastRefreshed = try series.takeLastRefreshed()
    if let name = series.metadata.removeValue(forKey: "Interval") {
      guard let interval = IntradayInterval(rawValue: name) else {
        throw NumberedTimeSeries.corrupted("Unknown interval \(name)")
      }
      self.interval = interval
    } else {
      self.interval = nil
    }
    self.outputSize = try series.takeOutputSize()
    self.timeZone = try series.takeTimeZone()
  }
}
