//
//  EconomicIndicatorRequest.swift
//

import Foundation
import HTTPRequestable

/// `REAL_GDP_PER_CAPITA`, `INFLATION`, `RETAIL_SALES`, `DURABLES`, `UNEMPLOYMENT` or `NONFARM_PAYROLL`.
@Endpoint
public struct EconomicIndicatorRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates an economic indicator request.
  ///
  /// - Parameter indicator: The indicator.
  public init(indicator: EconomicIndicator) {
    queryItems.append(URLQueryItem(name: "function", value: indicator.function.rawValue))
  }
}
