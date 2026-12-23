//
//  EarningsEstimatesRequest.swift
//

import Foundation
import HTTPRequestable

/// `EARNINGS_ESTIMATES`: analysts' annual and quarterly EPS and revenue estimates for a company.
@Endpoint(queryItems: ["function": Function.earningsEstimates.rawValue])
public struct EarningsEstimatesRequest: HTTPRequestConfigurable {
  public typealias ResultType = EarningsEstimates

  /// Creates an earnings estimates request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .earningsEstimates)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
