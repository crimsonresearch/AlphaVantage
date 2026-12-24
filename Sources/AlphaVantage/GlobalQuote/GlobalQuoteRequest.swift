//
//  GlobalQuoteRequest.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

@Endpoint(queryItems: ["function": Function.quote.rawValue])
public struct GlobalQuoteRequest: HTTPRequestConfigurable {
  public typealias ResultType = GlobalQuote

  /// Creates a quote request for one ticker.
  ///
  /// - Parameters:
  ///   - symbol: Global ticker, for example `IBM` or `300135.SHZ`.
  ///   - entitlement: `.realtime` or `.delayed` (15-minute) US market data; premium. Left `nil`, it is
  ///     not sent and Alpha Vantage returns end-of-day data.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String, entitlement: Entitlement? = nil) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .quote)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let entitlement {
      queryItems.append(URLQueryItem(name: "entitlement", value: entitlement.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(GlobalQuoteResponse.self, from: data).globalQuote
    }
  }
}
