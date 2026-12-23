//
//  DividendsRequest.swift
//

import Foundation
import HTTPRequestable

/// `DIVIDENDS`: historical and declared future dividends of an equity.
@Endpoint(queryItems: ["function": Function.dividends.rawValue])
public struct DividendsRequest: HTTPRequestConfigurable {
  public typealias ResultType = Dividends

  /// Creates a dividends request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .dividends)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
