//
//  FiscalQuarter.swift
//

import Foundation

/// A fiscal quarter, sent to and received from Alpha Vantage as `YYYYQn` (for example `2024Q1`).
public struct FiscalQuarter: Hashable, Sendable, Comparable, Codable, CustomStringConvertible {
  /// Four-digit fiscal year.
  public let year: Int
  /// Quarter, `1` through `4`.
  public let quarter: Int

  /// Creates a fiscal quarter.
  ///
  /// - Parameters:
  ///   - year: Four-digit fiscal year, `1000` through `9999`.
  ///   - quarter: Quarter, `1` through `4`.
  /// - Returns: `nil` if either value is out of range.
  public init?(year: Int, quarter: Int) {
    guard (1000 ... 9999).contains(year), (1 ... 4).contains(quarter) else {
      return nil
    }
    self.year = year
    self.quarter = quarter
  }

  /// Parses a `YYYYQn` string.
  ///
  /// - Parameter string: The quarter, for example `2024Q1`.
  /// - Returns: `nil` unless `string` is exactly four digits, `Q`, and `1` to `4`.
  public init?(_ string: String) {
    let bytes = Array(string.utf8)
    guard bytes.count == 6, bytes[4] == UInt8(ascii: "Q"),
          bytes[0 ..< 4].allSatisfy({ (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0) }),
          let year = Int(string.prefix(4)), let quarter = Int(string.suffix(1))
    else {
      return nil
    }
    self.init(year: year, quarter: quarter)
  }

  /// The quarter as `YYYYQn`.
  public var rawValue: String {
    "\(year)Q\(quarter)"
  }

  public var description: String {
    rawValue
  }

  public static func < (lhs: FiscalQuarter, rhs: FiscalQuarter) -> Bool {
    (lhs.year, lhs.quarter) < (rhs.year, rhs.quarter)
  }

  /// Decodes a `YYYYQn` string.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not `YYYYQn` with a quarter of 1 to 4.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let string = try container.decode(String.self)
    guard let quarter = FiscalQuarter(string) else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a YYYYQn quarter: \(string)")
    }
    self = quarter
  }

  /// Encodes as a `YYYYQn` string.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(rawValue)
  }
}
