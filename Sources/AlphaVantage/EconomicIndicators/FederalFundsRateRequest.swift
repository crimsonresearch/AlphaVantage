//
//  FederalFundsRateRequest.swift
//

import Foundation
import HTTPRequestable

/// `FEDERAL_FUNDS_RATE`: the effective federal funds rate, in percent.
@Endpoint(queryItems: ["function": Function.federalFundsRate.rawValue])
public struct FederalFundsRateRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates a federal funds rate request.
  ///
  /// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
  public init(interval: DailySeriesInterval? = nil) {
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
  }
}
