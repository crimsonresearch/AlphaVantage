//
//  CPIRequest.swift
//

import Foundation
import HTTPRequestable

/// `CPI`: the US consumer price index for all urban consumers (1982–1984 = 100).
@Endpoint(queryItems: ["function": Function.cpi.rawValue])
public struct CPIRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates a consumer price index request.
  ///
  /// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
  public init(interval: CPIInterval? = nil) {
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
  }
}
