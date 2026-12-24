//
//  SharesOutstandingRequest.swift
//

import Foundation
import HTTPRequestable

/// `SHARES_OUTSTANDING`: quarterly basic and diluted shares outstanding of a company.
@Endpoint(queryItems: ["function": Function.sharesOutstanding.rawValue])
public struct SharesOutstandingRequest: HTTPRequestConfigurable {
  public typealias ResultType = SharesOutstanding

  /// Creates a shares outstanding request.
  ///
  /// - Parameter symbol: Company symbol, for example `MSFT`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .sharesOutstanding)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
