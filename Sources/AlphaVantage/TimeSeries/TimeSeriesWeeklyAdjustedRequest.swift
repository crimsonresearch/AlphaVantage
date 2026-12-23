//
//  TimeSeriesWeeklyAdjustedRequest.swift
//

import Foundation
import HTTPRequestable

/// `TIME_SERIES_WEEKLY_ADJUSTED`: weekly OHLCV with adjusted close and weekly dividends, 25+ years.
@Endpoint(queryItems: ["function": Function.timeSeriesWeeklyAdjusted.rawValue])
public struct TimeSeriesWeeklyAdjustedRequest: HTTPRequestConfigurable {
  public typealias ResultType = AdjustedStockTimeSeries

  /// Creates a weekly adjusted time series request.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .timeSeriesWeeklyAdjusted)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try AdjustedStockTimeSeries.decode(from: data, seriesKey: "Weekly Adjusted Time Series", hasSplitCoefficient: false) }
  }
}
