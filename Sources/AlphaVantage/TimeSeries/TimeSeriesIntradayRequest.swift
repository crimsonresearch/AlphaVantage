//
//  TimeSeriesIntradayRequest.swift
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

@Endpoint(queryItems: ["function": Function.timeSeriesIntraday.rawValue])
public struct TimeSeriesIntradayRequest: HTTPRequestConfigurable {
  public typealias ResultType = StockTimeSeries

  /// The interval requested; the response must use it.
  public let interval: IntradayInterval

  /// Creates an intraday time series request. Optional parameters left `nil` are not sent,
  /// so Alpha Vantage applies its defaults.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM`.
  ///   - interval: Time between two consecutive data points.
  ///   - adjusted: `false` returns raw (as-traded) values. Alpha Vantage defaults to `true`
  ///     (adjusted for splits and dividends).
  ///   - extendedHours: `false` returns regular trading hours (9:30am to 4:00pm ET) only.
  ///     Alpha Vantage defaults to `true` (4:00am to 8:00pm ET).
  ///   - month: A month in history to query, since 2000-01. By default, the most recent days.
  ///   - outputSize: `.compact` (the default) returns the latest 100 data points. `.full` returns
  ///     the trailing 30 days, or the whole month when `month` is set.
  ///   - entitlement: `.realtime` or `.delayed` data (premium). By default, historical data.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String, interval: IntradayInterval, adjusted: Bool? = nil, extendedHours: Bool? = nil,
              month: YearMonth? = nil, outputSize: OutputSize? = nil, entitlement: Entitlement? = nil) throws
  {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .timeSeriesIntraday)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    self.interval = interval
    queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    if let adjusted {
      queryItems.append(URLQueryItem(name: "adjusted", value: String(adjusted)))
    }
    if let extendedHours {
      queryItems.append(URLQueryItem(name: "extended_hours", value: String(extendedHours)))
    }
    if let month {
      queryItems.append(URLQueryItem(name: "month", value: month.rawValue))
    }
    if let outputSize {
      queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
    }
    if let entitlement {
      queryItems.append(URLQueryItem(name: "entitlement", value: entitlement.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { [interval] data in try StockTimeSeries.decode(from: data, seriesKey: "Time Series (\(interval.rawValue))") }
  }
}
