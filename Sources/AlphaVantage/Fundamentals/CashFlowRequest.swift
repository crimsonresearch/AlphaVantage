//
//  CashFlowRequest.swift
//

import Foundation
import HTTPRequestable

/// `CASH_FLOW`: annual and quarterly cash flow statements of a company.
@Endpoint(queryItems: ["function": Function.cashFlow.rawValue])
public struct CashFlowRequest: HTTPRequestConfigurable {
  public typealias ResultType = FinancialStatements<CashFlow>

  /// Creates a cash flow statement request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
