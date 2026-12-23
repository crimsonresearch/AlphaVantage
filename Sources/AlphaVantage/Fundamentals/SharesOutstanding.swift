//
//  SharesOutstanding.swift
//

import Foundation

/// Quarterly basic and diluted shares outstanding of a company, from `SHARES_OUTSTANDING`.
public struct SharesOutstanding: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// One entry per fiscal quarter, in the order sent: latest first.
  public let quarters: [SharesOutstandingQuarter]

  /// Creates a shares outstanding history.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - quarters: One entry per fiscal quarter.
  public init(symbol: String, quarters: [SharesOutstandingQuarter]) {
    self.symbol = symbol
    self.quarters = quarters
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case quarters = "data"
  }
}

/// Shares outstanding at the end of one fiscal quarter.
///
/// A count is `nil` when Alpha Vantage has no value for it.
public struct SharesOutstandingQuarter: Codable, Hashable, Sendable {
  /// Last day of the fiscal quarter.
  public let date: MarketDay
  /// Diluted shares outstanding.
  public let diluted: Int64?
  /// Basic shares outstanding.
  public let basic: Int64?

  /// Creates a quarter's share counts.
  ///
  /// - Parameters:
  ///   - date: Last day of the fiscal quarter.
  ///   - diluted: Diluted shares outstanding.
  ///   - basic: Basic shares outstanding.
  public init(date: MarketDay, diluted: Int64?, basic: Int64?) {
    self.date = date
    self.diluted = diluted
    self.basic = basic
  }

  /// Decodes a quarter; the counts arrive as strings.
  ///
  /// - Throws: `DecodingError` if the date is missing, or a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.date = try container.decode(MarketDay.self, forKey: .date)
    self.diluted = try container.decodeAvailable(forKey: .diluted) { Int64($0) }
    self.basic = try container.decodeAvailable(forKey: .basic) { Int64($0) }
  }

  /// Encodes in Alpha Vantage's shape: counts as strings, `None` for a missing count.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(date, forKey: .date)
    try container.encodeAvailable(diluted, forKey: .diluted)
    try container.encodeAvailable(basic, forKey: .basic)
  }

  private enum CodingKeys: String, CodingKey {
    case date
    case diluted = "shares_outstanding_diluted"
    case basic = "shares_outstanding_basic"
  }
}
