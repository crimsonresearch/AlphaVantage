//
//  RealtimeOptionsRequest.swift
//

import Foundation
import HTTPRequestable

/// `REALTIME_OPTIONS`: the realtime US options chain for a symbol, sorted by expiration and then strike.
/// Premium (600 or 1200 requests per minute plans).
@Endpoint(queryItems: ["function": Function.realtimeOptions.rawValue])
public struct RealtimeOptionsRequest: HTTPRequestConfigurable {
  public typealias ResultType = [OptionContract]

  /// Creates a realtime options request. Optional parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - requireGreeks: `true` adds implied volatility and greeks. Alpha Vantage defaults to `false`.
  ///   - contract: One OCC contract ID, for example `IBM270115C00390000`, instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day. Alpha Vantage requires it to be today or later.
  /// - Throws: `AlphaVantageError.invalid` if `contract` is empty or whitespace.
  public init(symbol: String, requireGreeks: Bool? = nil, contract: String? = nil, expiration: MarketDay? = nil) throws {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let requireGreeks {
      queryItems.append(URLQueryItem(name: "require_greeks", value: String(requireGreeks)))
    }
    if let contract {
      let trimmed = contract.trimmingCharacters(in: .whitespaces)
      guard !trimmed.isEmpty else {
        throw AlphaVantageError.invalid("REALTIME_OPTIONS contract must not be empty")
      }
      queryItems.append(URLQueryItem(name: "contract", value: trimmed))
    }
    if let expiration {
      queryItems.append(URLQueryItem(name: "expiration", value: expiration.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(BulkDataResponse<OptionContract>.self, from: data).data
    }
  }
}
