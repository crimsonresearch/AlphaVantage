//
//  TimeSeriesMonthlyAdjustedRequest.swift
//

import Foundation
import HTTPRequestable

/// `TIME_SERIES_MONTHLY_ADJUSTED`: monthly OHLCV with adjusted close and monthly dividends, 25+ years.
@Endpoint(queryItems: ["function": Function.timeSeriesMonthlyAdjusted.rawValue])
public struct TimeSeriesMonthlyAdjustedRequest: HTTPRequestConfigurable {
  public typealias ResultType = TimeSeriesMonthlyAdjusted

  /// Creates a monthly adjusted time series request.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
