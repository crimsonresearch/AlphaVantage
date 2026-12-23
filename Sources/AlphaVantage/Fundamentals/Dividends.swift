//
//  Dividends.swift
//

import Foundation

/// Historical and declared future dividends of an equity, from `DIVIDENDS`.
public struct Dividends: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// Each dividend, in the order sent: latest ex-dividend date first.
  public let dividends: [Dividend]

  /// Creates a dividend history.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - dividends: Each dividend.
  public init(symbol: String, dividends: [Dividend]) {
    self.symbol = symbol
    self.dividends = dividends
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case dividends = "data"
  }
}

/// One dividend distribution.
///
/// A date is `nil` when Alpha Vantage has no value for it, which is common for older dividends.
public struct Dividend: Codable, Hashable, Sendable {
  /// First day the shares trade without the right to this dividend.
  public let exDividendDate: MarketDay
  /// Day the dividend was announced.
  public let declarationDate: MarketDay?
  /// Day a shareholder must be on record to receive the dividend.
  public let recordDate: MarketDay?
  /// Day the dividend is paid.
  public let paymentDate: MarketDay?
  /// Amount per share.
  public let amount: Decimal

  /// Creates a dividend.
  ///
  /// - Parameters:
  ///   - exDividendDate: Ex-dividend date.
  ///   - declarationDate: Day the dividend was announced.
  ///   - recordDate: Shareholder record date.
  ///   - paymentDate: Day the dividend is paid.
  ///   - amount: Amount per share.
  public init(exDividendDate: MarketDay, declarationDate: MarketDay?, recordDate: MarketDay?, paymentDate: MarketDay?, amount: Decimal) {
    self.exDividendDate = exDividendDate
    self.declarationDate = declarationDate
    self.recordDate = recordDate
    self.paymentDate = paymentDate
    self.amount = amount
  }

  /// Decodes a dividend; the amount arrives as a string.
  ///
  /// - Throws: `DecodingError` if the ex-dividend date or amount is missing, or a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.exDividendDate = try container.decode(MarketDay.self, forKey: .exDividendDate)
    self.declarationDate = try container.decodeAvailable(forKey: .declarationDate) { MarketDay($0) }
    self.recordDate = try container.decodeAvailable(forKey: .recordDate) { MarketDay($0) }
    self.paymentDate = try container.decodeAvailable(forKey: .paymentDate) { MarketDay($0) }
    self.amount = try container.decodeDecimalString(forKey: .amount)
  }

  /// Encodes in Alpha Vantage's shape: the amount as a string, `None` for a missing date.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(exDividendDate, forKey: .exDividendDate)
    try container.encode(declarationDate?.rawValue ?? "None", forKey: .declarationDate)
    try container.encode(recordDate?.rawValue ?? "None", forKey: .recordDate)
    try container.encode(paymentDate?.rawValue ?? "None", forKey: .paymentDate)
    try container.encode(amount.description, forKey: .amount)
  }

  private enum CodingKeys: String, CodingKey {
    case exDividendDate = "ex_dividend_date"
    case declarationDate = "declaration_date"
    case recordDate = "record_date"
    case paymentDate = "payment_date"
    case amount
  }
}
