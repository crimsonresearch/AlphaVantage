//
//  TimeSeriesDailyRequest.swift
//
//
//  Created by Waqar Malik on 11/18/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.timeSeriesDaily.rawValue])
public struct TimeSeriesDailyRequest: HTTPRequestConfigurable {
  public typealias ResultType = StockTimeSeries

  /// Creates a raw (as-traded) daily time series request.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM`, `TSCO.LON` or `SHOP.TRT`.
  ///   - outputSize: `.compact` (the default) returns the latest 100 data points. `.full` returns
  ///     25+ years of history and requires a premium key. Left `nil`, it is not sent.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String, outputSize: OutputSize? = nil) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .timeSeriesDaily)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let outputSize {
      queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try StockTimeSeries.decode(from: data, seriesKey: "Time Series (Daily)") }
  }
}
