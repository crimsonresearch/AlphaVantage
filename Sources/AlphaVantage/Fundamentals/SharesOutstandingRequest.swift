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
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
