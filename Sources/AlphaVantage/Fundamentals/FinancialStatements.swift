//
//  FinancialStatements.swift
//

import Foundation

/// Annual and quarterly financial reports of a company, from `INCOME_STATEMENT`, `BALANCE_SHEET` and `CASH_FLOW`.
///
/// `Report` is ``IncomeStatement``, ``BalanceSheet`` or ``CashFlow``.
public struct FinancialStatements<Report: Codable & Hashable & Sendable>: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// One report per fiscal year, in the order sent: latest first.
  public let annualReports: [Report]
  /// One report per fiscal quarter, in the order sent: latest first.
  public let quarterlyReports: [Report]

  /// Creates financial statements.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - annualReports: One report per fiscal year.
  ///   - quarterlyReports: One report per fiscal quarter.
  public init(symbol: String, annualReports: [Report], quarterlyReports: [Report]) {
    self.symbol = symbol
    self.annualReports = annualReports
    self.quarterlyReports = quarterlyReports
  }
}

extension KeyedEncodingContainer {
  /// Encodes `value` as Alpha Vantage sends it: a string, or `None` when there is no value.
  mutating func encodeAvailable(_ value: (some CustomStringConvertible)?, forKey key: Key) throws {
    try encode(value?.description ?? "None", forKey: key)
  }
}
