//
//  EarningsRequest.swift
//

import Foundation
import HTTPRequestable

/// `EARNINGS`: annual and quarterly earnings per share of a company, with estimates and surprise for quarters.
@Endpoint(queryItems: ["function": Function.earnings.rawValue])
public struct EarningsRequest: HTTPRequestConfigurable {
  public typealias ResultType = Earnings

  /// Creates an earnings request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .earnings)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
