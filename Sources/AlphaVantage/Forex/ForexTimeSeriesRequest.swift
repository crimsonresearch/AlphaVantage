//
//  ForexTimeSeriesRequest.swift
//

import Foundation
import HTTPRequestable

/// `FX_INTRADAY`, `FX_DAILY`, `FX_WEEKLY` or `FX_MONTHLY`: exchange rates of a currency pair over time.
@Endpoint
public struct ForexTimeSeriesRequest: HTTPRequestConfigurable {
  public typealias ResultType = ForexTimeSeries

  /// Creates a forex series request. Options left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `EUR`.
  ///   - to: Destination currency code, for example `USD`.
  ///   - period: Which series, with its options.
  /// - Throws: `AlphaVantageError.invalid` if `from` or `to` is empty or only whitespace.
  public init(from: String, to: String, period: ForexPeriod) throws {
    let from = try RequestValidation.required(from, "from", for: period.function)
    let to = try RequestValidation.required(to, "to", for: period.function)

    queryItems.append(URLQueryItem(name: "function", value: period.function.rawValue))
    queryItems.append(URLQueryItem(name: "from_symbol", value: from))
    queryItems.append(URLQueryItem(name: "to_symbol", value: to))
    switch period {
    case .intraday(let interval, let outputSize):
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
      if let outputSize {
        queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
      }
    case .daily(let outputSize):
      if let outputSize {
        queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
      }
    case .weekly, .monthly:
      break
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try ForexTimeSeries.decode(from: data) }
  }
}
