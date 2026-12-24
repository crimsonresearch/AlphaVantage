//
//  AnalyticsFixedWindowRequest.swift
//

import Foundation
import HTTPRequestable

/// `ANALYTICS_FIXED_WINDOW`: return analytics (mean, variance, correlation and more) for symbols over one window.
@Endpoint(queryItems: ["function": Function.analyticsFixedWindow.rawValue])
public struct AnalyticsFixedWindowRequest: HTTPRequestConfigurable {
  public typealias ResultType = AnalyticsFixedWindow

  /// Creates a fixed-window analytics request.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5), for example `["AAPL", "MSFT", "IBM"]`.
  ///   - range: The data range, for example `.dates(from:to:)` or `.trailing(6, .month)`.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use. Alpha Vantage defaults to close.
  ///   - calculations: Metrics to calculate, for example `[.mean, .standardDeviation(), .correlation()]`.
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, a blank symbol, no
  ///   calculations, an invalid range, or a non-positive histogram `bins` or autocorrelation `lag`.
  public init(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval, ohlc: AnalyticsOHLC? = nil,
              calculations: [AnalyticsCalculation]) throws
  {
    queryItems += try AnalyticsParameters.queryItems(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                     calculations: calculations, function: .analyticsFixedWindow)
  }
}
