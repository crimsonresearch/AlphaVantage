//
//  InstitutionalHoldingsRequest.swift
//

import Foundation
import HTTPRequestable

/// `INSTITUTIONAL_HOLDINGS`: institutional ownership and holdings for an equity.
@Endpoint(queryItems: ["function": Function.institutionalHoldings.rawValue])
public struct InstitutionalHoldingsRequest: HTTPRequestConfigurable {
  public typealias ResultType = InstitutionalHoldings

  /// Creates an institutional holdings request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .institutionalHoldings)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
