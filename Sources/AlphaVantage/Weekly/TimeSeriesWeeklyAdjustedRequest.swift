//
//  TimeSeriesWeeklyAdjustedRequest.swift
//

import Foundation
import HTTPRequestable

/// `TIME_SERIES_WEEKLY_ADJUSTED`: weekly OHLCV with adjusted close and weekly dividends, 25+ years.
@Endpoint(queryItems: ["function": Function.timeSeriesWeeklyAdjusted.rawValue])
public struct TimeSeriesWeeklyAdjustedRequest: HTTPRequestConfigurable {
  public typealias ResultType = TimeSeriesWeeklyAdjusted

  /// Creates a weekly adjusted time series request.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
