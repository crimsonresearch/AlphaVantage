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
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .cashFlow)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
