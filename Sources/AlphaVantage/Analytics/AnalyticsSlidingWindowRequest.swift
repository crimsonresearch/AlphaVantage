//
//  AnalyticsSlidingWindowRequest.swift
//

import Foundation
import HTTPRequestable

/// `ANALYTICS_SLIDING_WINDOW`: running return analytics (moving mean, variance, correlation and more) for
/// symbols over sliding windows.
@Endpoint(queryItems: ["function": Function.analyticsSlidingWindow.rawValue])
public struct AnalyticsSlidingWindowRequest: HTTPRequestConfigurable {
  public typealias ResultType = AnalyticsSlidingWindow

  /// Smallest window Alpha Vantage accepts.
  public static let minimumWindowSize = 10

  /// Creates a sliding-window analytics request.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5).
  ///   - range: The data range.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use. Alpha Vantage defaults to close.
  ///   - windowSize: Data points per window, at least 10; larger windows give more significant results.
  ///   - calculations: Metrics to calculate, from those with ``AnalyticsCalculation/supportsSlidingWindow``. Free
  ///     keys may request one per call.
  /// - Throws: `AlphaVantageError.invalid` for invalid symbols or range, no calculations, a window smaller than 10,
  ///   or a metric sliding windows don't support (min, max, max drawdown, histogram, autocorrelation).
  public init(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval, ohlc: AnalyticsOHLC? = nil,
              windowSize: Int, calculations: [AnalyticsCalculation]) throws
  {
    guard windowSize >= Self.minimumWindowSize else {
      throw AlphaVantageError.invalid("ANALYTICS_SLIDING_WINDOW needs a window of at least \(Self.minimumWindowSize), got \(windowSize)")
    }
    if let unsupported = calculations.first(where: { !$0.supportsSlidingWindow }) {
      throw AlphaVantageError.invalid("ANALYTICS_SLIDING_WINDOW does not support \(unsupported.name)")
    }
    var items = try AnalyticsParameters.queryItems(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                   calculations: calculations, function: .analyticsSlidingWindow)
    // Alpha Vantage's own example puts WINDOW_SIZE before CALCULATIONS.
    items.insert(URLQueryItem(name: "WINDOW_SIZE", value: String(windowSize)), at: items.count - 1)
    queryItems += items
  }
}
