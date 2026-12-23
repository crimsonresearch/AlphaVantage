//
//  RealGDPRequest.swift
//

import Foundation
import HTTPRequestable

/// `REAL_GDP`: US real gross domestic product, in billions of dollars.
@Endpoint(queryItems: ["function": Function.realGDP.rawValue])
public struct RealGDPRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates a real GDP request.
  ///
  /// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.annual`.
  public init(interval: RealGDPInterval? = nil) {
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
  }
}
