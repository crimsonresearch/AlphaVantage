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
  /// - Throws: `AlphaVantageError.invalid` if `from` or `to` is empty or only whitespace.
  public init(from: String, to: String) throws {
    let from = try RequestValidation.required(from, "from", for: .currencyExchangeRate)
    let to = try RequestValidation.required(to, "to", for: .currencyExchangeRate)

    queryItems.append(URLQueryItem(name: "from_currency", value: from))
    queryItems.append(URLQueryItem(name: "to_currency", value: to))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try CurrencyExchangeRate.decode(from: data) }
  }
}
