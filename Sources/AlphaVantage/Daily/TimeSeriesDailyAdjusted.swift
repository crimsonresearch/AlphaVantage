//
//  TimeSeriesDailyAdjusted.swift
//

import Foundation

/// Daily OHLCV with adjusted close and split/dividend events, from `TIME_SERIES_DAILY_ADJUSTED`.
public struct TimeSeriesDailyAdjusted: Codable, Hashable, Sendable {
  /// Same metadata as the raw daily series.
  public let metadata: TimeSeriesDaily.Metadata
  /// Bars keyed by trading date (`YYYY-MM-DD`).
  public let timeSeries: [String: DailyAdjustedQuote]

  /// Creates a daily adjusted series.
  ///
  /// - Parameters:
  ///   - metadata: Series metadata.
  ///   - timeSeries: Bars keyed by trading date.
  public init(metadata: TimeSeriesDaily.Metadata, timeSeries: [String: DailyAdjustedQuote]) {
    self.metadata = metadata
    self.timeSeries = timeSeries
  }

  private enum CodingKeys: String, CodingKey {
    case metadata = "Meta Data"
    case timeSeries = "Time Series (Daily)"
  }
}
