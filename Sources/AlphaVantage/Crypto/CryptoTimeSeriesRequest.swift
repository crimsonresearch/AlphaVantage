//
//  CryptoTimeSeriesRequest.swift
//

import Foundation
import HTTPRequestable

/// `CRYPTO_INTRADAY` or `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`: digital currency prices over time.
@Endpoint
public struct CryptoTimeSeriesRequest: HTTPRequestConfigurable {
  public typealias ResultType = CryptoTimeSeries

  /// Creates a digital currency series request. Options left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - symbol: Digital currency code, for example `BTC`.
  ///   - market: Market currency code, for example `EUR`.
  ///   - period: Which series, with its options.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` or `market` is empty or only whitespace.
  public init(symbol: String, market: String, period: CryptoPeriod) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: period.function)
    let market = try RequestValidation.required(market, "market", for: period.function)

    queryItems.append(URLQueryItem(name: "function", value: period.function.rawValue))
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    queryItems.append(URLQueryItem(name: "market", value: market))
    if case .intraday(let interval, let outputSize) = period {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
      if let outputSize {
        queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
      }
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try CryptoTimeSeries.decode(from: data) }
  }
}
