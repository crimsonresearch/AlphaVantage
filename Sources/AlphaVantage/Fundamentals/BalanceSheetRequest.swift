//
//  BalanceSheetRequest.swift
//

import Foundation
import HTTPRequestable

/// `BALANCE_SHEET`: annual and quarterly balance sheets of a company.
@Endpoint(queryItems: ["function": Function.balanceSheet.rawValue])
public struct BalanceSheetRequest: HTTPRequestConfigurable {
  public typealias ResultType = FinancialStatements<BalanceSheet>

  /// Creates a balance sheet request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .balanceSheet)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
