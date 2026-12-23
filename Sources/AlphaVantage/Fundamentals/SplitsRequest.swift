//
//  SplitsRequest.swift
//

import Foundation
import HTTPRequestable

/// `SPLITS`: historical share splits of an equity.
@Endpoint(queryItems: ["function": Function.splits.rawValue])
public struct SplitsRequest: HTTPRequestConfigurable {
  public typealias ResultType = Splits

  /// Creates a splits request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .splits)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
