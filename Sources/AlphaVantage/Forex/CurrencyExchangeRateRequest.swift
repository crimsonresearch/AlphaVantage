//
//  CurrencyExchangeRateRequest.swift
//

import Foundation
import HTTPRequestable

/// `CURRENCY_EXCHANGE_RATE`: the realtime exchange rate between two physical or digital currencies.
@Endpoint(queryItems: ["function": Function.currencyExchangeRate.rawValue])
public struct CurrencyExchangeRateRequest: HTTPRequestConfigurable {
  public typealias ResultType = CurrencyExchangeRate

  /// Creates an exchange rate request.
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `USD` or `BTC`.
  ///   - to: Destination currency code, for example `JPY` or `EUR`.
  public init(from: String, to: String) {
    queryItems.append(URLQueryItem(name: "from_currency", value: from))
    queryItems.append(URLQueryItem(name: "to_currency", value: to))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try CurrencyExchangeRate.decode(from: data) }
  }
}
