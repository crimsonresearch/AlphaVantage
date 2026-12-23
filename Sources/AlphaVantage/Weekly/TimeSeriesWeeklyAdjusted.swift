//
//  TimeSeriesWeeklyAdjusted.swift
//

import Foundation

/// Weekly OHLCV with adjusted close and weekly dividends, from `TIME_SERIES_WEEKLY_ADJUSTED`.
public struct TimeSeriesWeeklyAdjusted: Codable, Hashable, Sendable {
  /// Same metadata as the raw weekly series.
  public let metadata: TimeSeriesWeekly.Metadata
  /// Bars keyed by the last trading day of each week (`YYYY-MM-DD`).
  public let timeSeries: [String: PeriodAdjustedQuote]

  /// Creates a weekly adjusted series.
  ///
  /// - Parameters:
  ///   - metadata: Series metadata.
  ///   - timeSeries: Bars keyed by the last trading day of each week.
  public init(metadata: TimeSeriesWeekly.Metadata, timeSeries: [String: PeriodAdjustedQuote]) {
    self.metadata = metadata
    self.timeSeries = timeSeries
  }

  private enum CodingKeys: String, CodingKey {
    case metadata = "Meta Data"
    case timeSeries = "Weekly Adjusted Time Series"
  }
}
