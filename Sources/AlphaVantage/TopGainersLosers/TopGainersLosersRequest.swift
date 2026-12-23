//
//  TopGainersLosersRequest.swift
//
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

/// `TOP_GAINERS_LOSERS`: the top 20 gainers, losers and most actively traded tickers in the US market.
@Endpoint(queryItems: ["function": Function.topGainersLosers.rawValue])
public struct TopGainersLosersRequest: HTTPRequestConfigurable {
  public typealias ResultType = TopGainersLosers

  /// Creates a top gainers, losers and most actively traded request.
  ///
  /// - Parameter entitlement: `.realtime` or `.delayed` (15-minute) data during the US trading day; premium.
  ///   Left `nil`, it is not sent and Alpha Vantage returns end-of-day data.
  public init(entitlement: Entitlement? = nil) {
    if let entitlement {
      queryItems.append(URLQueryItem(name: "entitlement", value: entitlement.rawValue))
    }
  }
}
