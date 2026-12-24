//
//  Splits.swift
//

import Foundation

/// Historical share splits of an equity, from `SPLITS`.
public struct Splits: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// Each split, in the order sent: latest first.
  public let splits: [Split]

  /// Creates a split history.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - splits: Each split.
  public init(symbol: String, splits: [Split]) {
    self.symbol = symbol
    self.splits = splits
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case splits = "data"
  }
}

/// One share split.
public struct Split: Codable, Hashable, Sendable {
  /// Day the split took effect.
  public let effectiveDate: MarketDay
  /// New shares per old share: `2` for a 2-for-1 split, less than `1` for a reverse split.
  ///
  /// Not always a whole ratio: Alpha Vantage also lists adjustments such as IBM's 2021 spin-off of Kyndryl (`1.046`).
  public let factor: Decimal

  /// Creates a split.
  ///
  /// - Parameters:
  ///   - effectiveDate: Day the split took effect.
  ///   - factor: New shares per old share.
  public init(effectiveDate: MarketDay, factor: Decimal) {
    self.effectiveDate = effectiveDate
    self.factor = factor
  }

  /// Decodes a split; the factor arrives as a string.
  ///
  /// - Throws: `DecodingError` if a field is missing or malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.effectiveDate = try container.decode(MarketDay.self, forKey: .effectiveDate)
    self.factor = try container.decodeDecimalString(forKey: .factor)
  }

  /// Encodes in Alpha Vantage's shape, with the factor as a string.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(effectiveDate, forKey: .effectiveDate)
    try container.encode(factor.description, forKey: .factor)
  }

  private enum CodingKeys: String, CodingKey {
    case effectiveDate = "effective_date"
    case factor = "split_factor"
  }
}
