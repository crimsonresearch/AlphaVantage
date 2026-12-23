//
//  TimeSeriesMonthlyAdjustedRequest.swift
//

import Foundation
import HTTPRequestable

/// `TIME_SERIES_MONTHLY_ADJUSTED`: monthly OHLCV with adjusted close and monthly dividends, 25+ years.
@Endpoint(queryItems: ["function": Function.timeSeriesMonthlyAdjusted.rawValue])
public struct TimeSeriesMonthlyAdjustedRequest: HTTPRequestConfigurable {
  public typealias ResultType = AdjustedStockTimeSeries

  /// Creates a monthly adjusted time series request.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .timeSeriesMonthlyAdjusted)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try AdjustedStockTimeSeries.decode(from: data, seriesKey: "Monthly Adjusted Time Series", hasSplitCoefficient: false) }
  }
}
