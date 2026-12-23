//
//  AlphaVantage+TechnicalIndicators.swift
//
//  Technical indicators.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches a technical indicator, for example a 20-period SMA or MACD, for an equity or forex pair.
  ///
  /// ```swift
  /// let sma = try await api.technicalIndicator(.sma(timePeriod: 20, seriesType: .close), symbol: "IBM", interval: .daily)
  /// let latest = sma.values.first?.value
  /// ```
  ///
  /// - Parameters:
  ///   - indicator: The indicator and its parameters.
  ///   - symbol: Equity or forex pair, for example `IBM` or `USDEUR`.
  ///   - interval: Time between data points. VWAP takes intraday intervals only.
  ///   - month: For intraday intervals, a month of history since 2000-01. `nil` returns the latest days.
  ///   - entitlement: `.realtime` or `.delayed` data (premium). `nil` returns historical data.
  /// - Returns: The indicator's values, latest first.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters (see ``TechnicalIndicatorRequest``), or network,
  ///   HTTP or decoding errors. Decoding throws if a data point lacks one of the indicator's fields or has another.
  func technicalIndicator(_ indicator: TechnicalIndicator, symbol: String, interval: IndicatorInterval,
                          month: YearMonth? = nil, entitlement: Entitlement? = nil) async throws -> TechnicalIndicatorSeries
  {
    try await object(for: TechnicalIndicatorRequest(indicator: indicator, symbol: symbol, interval: interval, month: month,
                                                    entitlement: entitlement))
  }
}
