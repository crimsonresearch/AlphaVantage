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
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .incomeStatement)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
