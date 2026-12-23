//
//  CompanyOverviewRequest.swift
//

import Foundation
import HTTPRequestable

/// `OVERVIEW`: company information, financial ratios and key metrics for an equity.
@Endpoint(queryItems: ["function": Function.companyOverview.rawValue])
public struct CompanyOverviewRequest: HTTPRequestConfigurable {
  public typealias ResultType = CompanyOverview

  /// Creates a company overview request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
