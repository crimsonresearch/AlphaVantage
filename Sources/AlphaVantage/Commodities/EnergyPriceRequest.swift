//
//  EnergyPriceRequest.swift
//

import Foundation
import HTTPRequestable

/// `WTI`, `BRENT` or `NATURAL_GAS`: energy prices.
@Endpoint
public struct EnergyPriceRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates an energy price request.
  ///
  /// - Parameters:
  ///   - energy: The commodity.
  ///   - interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
  public init(energy: Energy, interval: DailySeriesInterval? = nil) {
    queryItems.append(URLQueryItem(name: "function", value: energy.function.rawValue))
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
  }
}
