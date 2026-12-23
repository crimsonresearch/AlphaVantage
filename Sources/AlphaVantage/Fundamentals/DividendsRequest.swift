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
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
