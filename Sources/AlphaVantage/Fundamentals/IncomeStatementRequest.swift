//
//  IncomeStatementRequest.swift
//

import Foundation
import HTTPRequestable

/// `INCOME_STATEMENT`: annual and quarterly income statements of a company.
@Endpoint(queryItems: ["function": Function.incomeStatement.rawValue])
public struct IncomeStatementRequest: HTTPRequestConfigurable {
  public typealias ResultType = FinancialStatements<IncomeStatement>

  /// Creates an income statement request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
