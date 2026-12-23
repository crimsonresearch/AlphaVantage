//
//  ETFProfileRequest.swift
//

import Foundation
import HTTPRequestable

/// `ETF_PROFILE`: key metrics, sector allocation and holdings of an ETF.
@Endpoint(queryItems: ["function": Function.etfProfile.rawValue])
public struct ETFProfileRequest: HTTPRequestConfigurable {
  public typealias ResultType = ETFProfile

  /// Creates an ETF profile request.
  ///
  /// - Parameter symbol: ETF symbol, for example `QQQ`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
