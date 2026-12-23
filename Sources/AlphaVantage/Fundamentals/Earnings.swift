//
//  Earnings.swift
//

import Foundation

/// Annual and quarterly earnings per share of a company, from `EARNINGS`.
public struct Earnings: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// One entry per fiscal year, in the order sent: latest first.
  public let annualEarnings: [AnnualEarnings]
  /// One entry per fiscal quarter, with the consensus estimate and surprise, in the order sent: latest first.
  public let quarterlyEarnings: [QuarterlyEarnings]

  /// Creates an earnings history.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - annualEarnings: One entry per fiscal year.
  ///   - quarterlyEarnings: One entry per fiscal quarter.
  public init(symbol: String, annualEarnings: [AnnualEarnings], quarterlyEarnings: [QuarterlyEarnings]) {
    self.symbol = symbol
    self.annualEarnings = annualEarnings
    self.quarterlyEarnings = quarterlyEarnings
  }
}

/// Earnings per share for one fiscal year.
public struct AnnualEarnings: Codable, Hashable, Sendable {
  /// Last day of the fiscal year.
  public let fiscalDateEnding: MarketDay
  /// Reported earnings per share. `nil` when Alpha Vantage has no value.
  public let reportedEPS: Decimal?

  /// Creates a fiscal year's earnings.
  ///
  /// - Parameters:
  ///   - fiscalDateEnding: Last day of the fiscal year.
  ///   - reportedEPS: Reported earnings per share.
  public init(fiscalDateEnding: MarketDay, reportedEPS: Decimal?) {
    self.fiscalDateEnding = fiscalDateEnding
    self.reportedEPS = reportedEPS
  }

  /// Decodes a fiscal year's earnings; the EPS arrives as a string.
  ///
  /// - Throws: `DecodingError` if the fiscal date is missing, or the EPS is present but malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.fiscalDateEnding = try container.decode(MarketDay.self, forKey: .fiscalDateEnding)
    self.reportedEPS = try container.decodeAvailable(forKey: .reportedEPS, NumberString.decimal)
  }

  /// Encodes in Alpha Vantage's shape: the EPS as a string, `None` when missing.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(fiscalDateEnding, forKey: .fiscalDateEnding)
    try container.encodeAvailable(reportedEPS, forKey: .reportedEPS)
  }

  private enum CodingKeys: String, CodingKey {
    case fiscalDateEnding
    case reportedEPS
  }
}

/// Earnings per share for one fiscal quarter, with the consensus estimate.
///
/// A value is `nil` when Alpha Vantage has none, which is common for estimates of older quarters.
public struct QuarterlyEarnings: Codable, Hashable, Sendable {
  /// Last day of the fiscal quarter.
  public let fiscalDateEnding: MarketDay
  /// Day the earnings were reported.
  public let reportedDate: MarketDay?
  /// Reported earnings per share.
  public let reportedEPS: Decimal?
  /// Consensus estimate of earnings per share.
  public let estimatedEPS: Decimal?
  /// Reported minus estimated earnings per share.
  public let surprise: Decimal?
  /// Surprise relative to the estimate, in percentage points (`2.4306` is 2.4306%).
  public let surprisePercentage: Double?
  /// Whether the earnings were reported before the market opened or after it closed.
  public let reportTime: ReportTime?

  /// Creates a fiscal quarter's earnings.
  ///
  /// - Parameters:
  ///   - fiscalDateEnding: Last day of the fiscal quarter.
  ///   - reportedDate: Day the earnings were reported.
  ///   - reportedEPS: Reported earnings per share.
  ///   - estimatedEPS: Consensus estimate of earnings per share.
  ///   - surprise: Reported minus estimated earnings per share.
  ///   - surprisePercentage: Surprise in percentage points.
  ///   - reportTime: Before the market opened or after it closed.
  public init(fiscalDateEnding: MarketDay, reportedDate: MarketDay?, reportedEPS: Decimal?, estimatedEPS: Decimal?,
              surprise: Decimal?, surprisePercentage: Double?, reportTime: ReportTime?)
  {
    self.fiscalDateEnding = fiscalDateEnding
    self.reportedDate = reportedDate
    self.reportedEPS = reportedEPS
    self.estimatedEPS = estimatedEPS
    self.surprise = surprise
    self.surprisePercentage = surprisePercentage
    self.reportTime = reportTime
  }

  /// Decodes a fiscal quarter's earnings; numbers arrive as strings.
  ///
  /// - Throws: `DecodingError` if the fiscal date is missing, or a value that is present is malformed, including a
  ///   report time other than `pre-market` or `post-market`.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.fiscalDateEnding = try container.decode(MarketDay.self, forKey: .fiscalDateEnding)
    self.reportedDate = try container.decodeAvailable(forKey: .reportedDate) { MarketDay($0) }
    self.reportedEPS = try container.decodeAvailable(forKey: .reportedEPS, NumberString.decimal)
    self.estimatedEPS = try container.decodeAvailable(forKey: .estimatedEPS, NumberString.decimal)
    self.surprise = try container.decodeAvailable(forKey: .surprise, NumberString.decimal)
    self.surprisePercentage = try container.decodeAvailable(forKey: .surprisePercentage) { NumberString.decimal($0)?.doubleValue }
    self.reportTime = try container.decodeAvailable(forKey: .reportTime) { ReportTime(rawValue: $0) }
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `None` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(fiscalDateEnding, forKey: .fiscalDateEnding)
    try container.encodeAvailable(reportedDate, forKey: .reportedDate)
    try container.encodeAvailable(reportedEPS, forKey: .reportedEPS)
    try container.encodeAvailable(estimatedEPS, forKey: .estimatedEPS)
    try container.encodeAvailable(surprise, forKey: .surprise)
    try container.encodeAvailable(surprisePercentage, forKey: .surprisePercentage)
    try container.encodeAvailable(reportTime?.rawValue, forKey: .reportTime)
  }

  private enum CodingKeys: String, CodingKey {
    case fiscalDateEnding
    case reportedDate
    case reportedEPS
    case estimatedEPS
    case surprise
    case surprisePercentage
    case reportTime
  }
}
