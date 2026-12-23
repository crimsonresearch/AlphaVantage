//
//  InsiderTransaction.swift
//

import Foundation

/// SEC Form 4 transaction code, reported by `INSIDER_TRANSACTIONS` in `acquisition_or_disposal`.
///
/// Alpha Vantage documents A, F, G, I, J, M, P and S. The other SEC codes are included so filings that use them
/// decode; an unknown code still fails decoding.
public enum InsiderTransactionCode: String, Codable, Hashable, CaseIterable, Sendable {
  /// Grant, award or other acquisition (Rule 16b-3(d)), typically compensation.
  case grant = "A"
  /// Payment of exercise price or tax liability with shares delivered or withheld.
  case paymentOfExercisePriceOrTax = "F"
  /// Bona fide gift, given or received.
  case gift = "G"
  /// Discretionary transaction under an employee benefit plan (Rule 16b-3(f)).
  case discretionary = "I"
  /// Other acquisition or disposition, explained in the filing.
  case other = "J"
  /// Exercise or conversion of a derivative security, such as an employee stock option.
  case exerciseOrConversion = "M"
  /// Open-market or private purchase.
  case purchase = "P"
  /// Open-market or private sale.
  case sale = "S"
  /// Conversion of a derivative security (SEC code, not documented by Alpha Vantage).
  case conversion = "C"
  /// Disposition to the issuer (SEC code).
  case dispositionToIssuer = "D"
  /// Expiration of a short derivative position (SEC code).
  case expirationOfShortDerivative = "E"
  /// Expiration or cancellation of a long derivative position with value received (SEC code).
  case expirationOfLongDerivative = "H"
  /// Equity swap or similar instrument (SEC code).
  case equitySwap = "K"
  /// Small acquisition under Rule 16a-6 (SEC code).
  case smallAcquisition = "L"
  /// Exercise of an out-of-the-money derivative security (SEC code).
  case outOfTheMoneyExercise = "O"
  /// Disposition from a tender of shares in a change-of-control transaction (SEC code).
  case tender = "U"
  /// Transaction voluntarily reported earlier than required (SEC code).
  case voluntarilyReported = "V"
  /// Acquisition or disposition by will or the laws of descent (SEC code).
  case inheritance = "W"
  /// Exercise of an in-the-money or at-the-money derivative security (SEC code).
  case inTheMoneyExercise = "X"
  /// Deposit into or withdrawal from a voting trust (SEC code).
  case votingTrust = "Z"

  /// `true` for open-market or private purchases and sales (P and S), which Alpha Vantage notes are usually
  /// the most relevant for insider trading analysis.
  public var isOpenMarketTrade: Bool {
    self == .purchase || self == .sale
  }

  /// `true` for codes generally tied to equity compensation (A, M and F), which Alpha Vantage notes should not
  /// be read as discretionary buying or selling.
  public var isEquityCompensation: Bool {
    self == .grant || self == .exerciseOrConversion || self == .paymentOfExercisePriceOrTax
  }
}

/// One insider transaction by a key stakeholder (founder, executive, board member) of a company.
public struct InsiderTransaction: Codable, Hashable, Sendable {
  /// Trade date.
  public let transactionDate: MarketDay
  /// Company ticker.
  public let ticker: String
  /// Insider's name, as filed (usually `LAST, FIRST`).
  public let executive: String
  /// Insider's role, for example `Director` or `Senior Vice President`.
  public let executiveTitle: String
  /// Security traded, for example `Common Stock` or `Rst. Stock Unit`.
  public let securityType: String
  /// SEC transaction code.
  public let transactionCode: InsiderTransactionCode
  /// Number of shares; can be fractional.
  public let shares: Decimal
  /// Price per share. `0` when there is none, as for most grants, awards and gifts.
  public let sharePrice: Decimal

  /// Creates a transaction.
  ///
  /// - Parameters:
  ///   - transactionDate: Trade date.
  ///   - ticker: Company ticker.
  ///   - executive: Insider's name.
  ///   - executiveTitle: Insider's role.
  ///   - securityType: Security traded.
  ///   - transactionCode: SEC transaction code.
  ///   - shares: Number of shares.
  ///   - sharePrice: Price per share.
  public init(transactionDate: MarketDay, ticker: String, executive: String, executiveTitle: String, securityType: String,
              transactionCode: InsiderTransactionCode, shares: Decimal, sharePrice: Decimal)
  {
    self.transactionDate = transactionDate
    self.ticker = ticker
    self.executive = executive
    self.executiveTitle = executiveTitle
    self.securityType = securityType
    self.transactionCode = transactionCode
    self.shares = shares
    self.sharePrice = sharePrice
  }

  /// Shares times price.
  public var value: Decimal {
    shares * sharePrice
  }

  /// Decodes a transaction.
  ///
  /// - Throws: `DecodingError` if a field is missing, the date is malformed, the code is unknown, or `shares` or
  ///   `share_price` is not a number.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.transactionDate = try container.decode(MarketDay.self, forKey: .transactionDate)
    self.ticker = try container.decode(String.self, forKey: .ticker)
    self.executive = try container.decode(String.self, forKey: .executive)
    self.executiveTitle = try container.decode(String.self, forKey: .executiveTitle)
    self.securityType = try container.decode(String.self, forKey: .securityType)
    self.transactionCode = try container.decode(InsiderTransactionCode.self, forKey: .transactionCode)
    self.shares = try container.decodeDecimalString(forKey: .shares)
    self.sharePrice = try container.decodeDecimalString(forKey: .sharePrice)
  }

  /// Encodes in Alpha Vantage's shape, with numbers as strings.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(transactionDate, forKey: .transactionDate)
    try container.encode(ticker, forKey: .ticker)
    try container.encode(executive, forKey: .executive)
    try container.encode(executiveTitle, forKey: .executiveTitle)
    try container.encode(securityType, forKey: .securityType)
    try container.encode(transactionCode, forKey: .transactionCode)
    try container.encode("\(shares)", forKey: .shares)
    try container.encode("\(sharePrice)", forKey: .sharePrice)
  }

  private enum CodingKeys: String, CodingKey {
    case transactionDate = "transaction_date"
    case ticker
    case executive
    case executiveTitle = "executive_title"
    case securityType = "security_type"
    case transactionCode = "acquisition_or_disposal"
    case shares
    case sharePrice = "share_price"
  }
}
