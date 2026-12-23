//
//  TimeSeriesDailyAdjustedRequest.swift
//

import Foundation
import HTTPRequestable

/// `TIME_SERIES_DAILY_ADJUSTED`: daily OHLCV with adjusted close and split/dividend events. Premium.
@Endpoint(queryItems: ["function": Function.timeSeriesDailyAdjusted.rawValue])
public struct TimeSeriesDailyAdjustedRequest: HTTPRequestConfigurable {
  public typealias ResultType = AdjustedStockTimeSeries

  /// Creates a daily adjusted time series request. Optional parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM`, `TSCO.LON` or `SHOP.TRT`.
  ///   - outputSize: `.compact` (the default) returns the latest 100 data points; `.full` returns 25+ years.
  ///   - entitlement: `.realtime` or `.delayed` data during the US trading day. By default, historical data.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String, outputSize: OutputSize? = nil, entitlement: Entitlement? = nil) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .timeSeriesDailyAdjusted)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let outputSize {
      queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
    }
    if let entitlement {
      queryItems.append(URLQueryItem(name: "entitlement", value: entitlement.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try AdjustedStockTimeSeries.decode(from: data, seriesKey: "Time Series (Daily)", hasSplitCoefficient: true) }
  }
}
