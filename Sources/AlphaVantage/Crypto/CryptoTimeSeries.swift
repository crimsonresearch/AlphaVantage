//
//  CryptoTimeSeries.swift
//

import Foundation

/// Prices and volume of a digital currency in a market currency over time, from `CRYPTO_INTRADAY` or
/// `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`.
public struct CryptoTimeSeries: Codable, Hashable, Sendable {
  /// Alpha Vantage's description, for example `Daily Prices and Volumes for Digital Currency`.
  public let information: String
  /// Digital currency code, for example `BTC`.
  public let symbol: String
  /// Digital currency name, for example `Bitcoin`.
  public let name: String
  /// Market currency code, for example `EUR`.
  public let market: String
  /// Market currency name, for example `Euro`.
  public let marketName: String
  /// The latest bar's timestamp, in ``timeZone``.
  public let lastRefreshed: MarketTimestamp
  /// The intraday interval; `nil` for daily, weekly and monthly series.
  public let interval: IntradayInterval?
  /// The output size; sent for intraday series only.
  public let outputSize: OutputSize?
  /// The time zone of the timestamps, usually UTC.
  public let timeZone: TimeZone
  /// The bars, latest first.
  public let bars: [CryptoBar]

  /// Creates a series.
  ///
  /// - Parameters:
  ///   - information: Alpha Vantage's description.
  ///   - symbol: Digital currency code.
  ///   - name: Digital currency name.
  ///   - market: Market currency code.
  ///   - marketName: Market currency name.
  ///   - lastRefreshed: The latest bar's timestamp.
  ///   - interval: The intraday interval.
  ///   - outputSize: The output size.
  ///   - timeZone: The time zone of the timestamps.
  ///   - bars: The bars, latest first.
  public init(information: String, symbol: String, name: String, market: String, marketName: String, lastRefreshed: MarketTimestamp,
              interval: IntradayInterval?, outputSize: OutputSize?, timeZone: TimeZone, bars: [CryptoBar])
  {
    self.information = information
    self.symbol = symbol
    self.name = name
    self.market = market
    self.marketName = marketName
    self.lastRefreshed = lastRefreshed
    self.interval = interval
    self.outputSize = outputSize
    self.timeZone = timeZone
    self.bars = bars
  }

  /// Reads Alpha Vantage's response. Intraday volumes arrive as JSON numbers, the others as strings; both decode.
  ///
  /// - Throws: `DecodingError` for missing metadata, an unknown interval, output size or time zone, or a malformed
  ///   timestamp, price or volume.
  static func decode(from data: Data) throws -> CryptoTimeSeries {
    var series = try NumberedTimeSeries(data: data, seriesPrefix: "Time Series ",
                                        fields: ["open", "high", "low", "close", "volume"])
    let information = try series.take("Information")
    let symbol = try series.take("Digital Currency Code")
    let name = try series.take("Digital Currency Name")
    let market = try series.take("Market Code")
    let marketName = try series.take("Market Name")
    let lastRefreshed = try series.takeLastRefreshed()
    var interval: IntradayInterval?
    if let value = series.metadata.removeValue(forKey: "Interval") {
      guard let parsed = IntradayInterval(rawValue: value) else {
        throw NumberedTimeSeries.corrupted("Unknown interval \(value)")
      }
      interval = parsed
    }
    let outputSize = try series.takeOutputSize()
    let timeZone = try series.takeTimeZone()
    let bars = try series.rows.map { row in
      func number(_ field: String) throws -> Decimal {
        try NumberedTimeSeries.decimal(row.fields[field], field: field, timestamp: row.timestamp)
      }
      return try CryptoBar(timestamp: row.timestamp, open: number("open"), high: number("high"), low: number("low"),
                           close: number("close"), volume: number("volume"))
    }
    return CryptoTimeSeries(information: information, symbol: symbol, name: name, market: market, marketName: marketName,
                            lastRefreshed: lastRefreshed, interval: interval, outputSize: outputSize, timeZone: timeZone, bars: bars)
  }
}

/// One bar of a ``CryptoTimeSeries``. Prices are in the market currency.
public struct CryptoBar: Codable, Hashable, Sendable {
  /// `YYYY-MM-DD`, or `YYYY-MM-DD HH:MM:SS` for intraday series. The current, incomplete week or month is dated by
  /// today.
  public let timestamp: MarketTimestamp
  /// Opening price.
  public let open: Decimal
  /// Highest price.
  public let high: Decimal
  /// Lowest price.
  public let low: Decimal
  /// Closing price.
  public let close: Decimal
  /// Volume traded, in units of the digital currency.
  public let volume: Decimal

  /// Creates a bar.
  ///
  /// - Parameters:
  ///   - timestamp: The bar's timestamp.
  ///   - open: Opening price.
  ///   - high: Highest price.
  ///   - low: Lowest price.
  ///   - close: Closing price.
  ///   - volume: Volume traded.
  public init(timestamp: MarketTimestamp, open: Decimal, high: Decimal, low: Decimal, close: Decimal, volume: Decimal) {
    self.timestamp = timestamp
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.volume = volume
  }
}
