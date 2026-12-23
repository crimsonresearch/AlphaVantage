//
//  TimeSeriesMonthlyAdjusted.swift
//

import Foundation

/// Monthly OHLCV with adjusted close and monthly dividends, from `TIME_SERIES_MONTHLY_ADJUSTED`.
public struct TimeSeriesMonthlyAdjusted: Codable, Hashable, Sendable {
  /// Same metadata as the raw monthly series.
  public let metadata: TimeSeriesMonthly.Metadata
  /// Bars keyed by the last trading day of each month (`YYYY-MM-DD`).
  public let timeSeries: [String: PeriodAdjustedQuote]

  /// Creates a monthly adjusted series.
  ///
  /// - Parameters:
  ///   - metadata: Series metadata.
  ///   - timeSeries: Bars keyed by the last trading day of each month.
  public init(metadata: TimeSeriesMonthly.Metadata, timeSeries: [String: PeriodAdjustedQuote]) {
    self.metadata = metadata
    self.timeSeries = timeSeries
  }

  private enum CodingKeys: String, CodingKey {
    case metadata = "Meta Data"
    case timeSeries = "Monthly Adjusted Time Series"
  }
}
