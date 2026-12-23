//
//  ForexTimeSeries.swift
//

import Foundation

/// Open, high, low and close exchange rates of a currency pair over time, from `FX_INTRADAY`, `FX_DAILY`, `FX_WEEKLY`
/// or `FX_MONTHLY`.
public struct ForexTimeSeries: Codable, Hashable, Sendable {
  /// Alpha Vantage's description, for example `Forex Daily Prices (open, high, low, close)`.
  public let information: String
  /// Source currency code, for example `EUR`.
  public let fromSymbol: String
  /// Destination currency code, for example `USD`.
  public let toSymbol: String
  /// The latest bar's timestamp, in ``timeZone``.
  public let lastRefreshed: MarketTimestamp
  /// The intraday interval; `nil` for daily, weekly and monthly series.
  public let interval: IntradayInterval?
  /// The output size; sent for intraday and daily series only.
  public let outputSize: OutputSize?
  /// The time zone of the timestamps, usually UTC.
  public let timeZone: TimeZone
  /// The bars, latest first.
  public let bars: [ForexBar]

  /// Creates a series.
  ///
  /// - Parameters:
  ///   - information: Alpha Vantage's description.
  ///   - fromSymbol: Source currency code.
  ///   - toSymbol: Destination currency code.
  ///   - lastRefreshed: The latest bar's timestamp.
  ///   - interval: The intraday interval.
  ///   - outputSize: The output size.
  ///   - timeZone: The time zone of the timestamps.
  ///   - bars: The bars, latest first.
  public init(information: String, fromSymbol: String, toSymbol: String, lastRefreshed: MarketTimestamp, interval: IntradayInterval?,
              outputSize: OutputSize?, timeZone: TimeZone, bars: [ForexBar])
  {
    self.information = information
    self.fromSymbol = fromSymbol
    self.toSymbol = toSymbol
    self.lastRefreshed = lastRefreshed
    self.interval = interval
    self.outputSize = outputSize
    self.timeZone = timeZone
    self.bars = bars
  }

  /// Reads Alpha Vantage's response.
  ///
  /// - Throws: `DecodingError` for missing metadata, an unknown interval, output size or time zone, or a malformed
  ///   timestamp or rate.
  static func decode(from data: Data) throws -> ForexTimeSeries {
    var series = try NumberedTimeSeries(data: data, seriesPrefix: "Time Series FX (", fields: ["open", "high", "low", "close"])
    let information = try series.take("Information")
    let fromSymbol = try series.take("From Symbol")
    let toSymbol = try series.take("To Symbol")
    let lastRefreshed = try series.takeLastRefreshed()
    var interval: IntradayInterval?
    if let name = series.metadata.removeValue(forKey: "Interval") {
      guard let value = IntradayInterval(rawValue: name) else {
        throw NumberedTimeSeries.corrupted("Unknown interval \(name)")
      }
      interval = value
    }
    let outputSize = try series.takeOutputSize()
    let timeZone = try series.takeTimeZone()
    let bars = try series.rows.map { row in
      try ForexBar(timestamp: row.timestamp,
                   open: NumberedTimeSeries.decimal(row.fields["open"], field: "open", timestamp: row.timestamp),
                   high: NumberedTimeSeries.decimal(row.fields["high"], field: "high", timestamp: row.timestamp),
                   low: NumberedTimeSeries.decimal(row.fields["low"], field: "low", timestamp: row.timestamp),
                   close: NumberedTimeSeries.decimal(row.fields["close"], field: "close", timestamp: row.timestamp))
    }
    return ForexTimeSeries(information: information, fromSymbol: fromSymbol, toSymbol: toSymbol, lastRefreshed: lastRefreshed,
                           interval: interval, outputSize: outputSize, timeZone: timeZone, bars: bars)
  }
}

/// One bar of a ``ForexTimeSeries``: units of the destination currency per unit of the source currency.
public struct ForexBar: Codable, Hashable, Sendable {
  /// `YYYY-MM-DD`, or `YYYY-MM-DD HH:MM:SS` for intraday series. Weekly and monthly bars are dated by their last
  /// trading day.
  public let timestamp: MarketTimestamp
  /// Opening rate.
  public let open: Decimal
  /// Highest rate.
  public let high: Decimal
  /// Lowest rate.
  public let low: Decimal
  /// Closing rate.
  public let close: Decimal

  /// Creates a bar.
  ///
  /// - Parameters:
  ///   - timestamp: The bar's timestamp.
  ///   - open: Opening rate.
  ///   - high: Highest rate.
  ///   - low: Lowest rate.
  ///   - close: Closing rate.
  public init(timestamp: MarketTimestamp, open: Decimal, high: Decimal, low: Decimal, close: Decimal) {
    self.timestamp = timestamp
    self.open = open
    self.high = high
    self.low = low
    self.close = close
  }
}
