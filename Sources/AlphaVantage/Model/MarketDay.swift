//
//  MarketDay.swift
//

import Foundation

/// A calendar date, sent to and received from Alpha Vantage as `YYYY-MM-DD` (for example `2027-01-15`).
///
/// Has no time zone: it names a trading day, not an instant.
public struct MarketDay: Hashable, Sendable, Comparable, Codable, CustomStringConvertible {
  /// Four-digit year.
  public let year: Int
  /// Month, `1` through `12`.
  public let month: Int
  /// Day of the month.
  public let day: Int

  /// Creates a day.
  ///
  /// - Parameters:
  ///   - year: Four-digit year, `1000` through `9999`.
  ///   - month: Month, `1` through `12`.
  ///   - day: Day of the month.
  /// - Returns: `nil` if the date doesn't exist, for example February 30.
  public init?(year: Int, month: Int, day: Int) {
    // Gregorian arithmetic rather than a Calendar: this runs for every date in large option chains.
    guard (1000 ... 9999).contains(year), (1 ... 12).contains(month) else {
      return nil
    }
    let isLeapYear = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    let daysInMonth = [31, isLeapYear ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1]
    guard (1 ... daysInMonth).contains(day) else {
      return nil
    }
    self.year = year
    self.month = month
    self.day = day
  }

  /// Parses a `YYYY-MM-DD` string.
  ///
  /// - Parameter string: The date, for example `2027-01-15`.
  /// - Returns: `nil` unless `string` is exactly `YYYY-MM-DD` and names a real date.
  public init?(_ string: String) {
    let bytes = Array(string.utf8)
    guard bytes.count == 10, bytes[4] == UInt8(ascii: "-"), bytes[7] == UInt8(ascii: "-"),
          let year = Int(string.prefix(4)), let month = Int(string.dropFirst(5).prefix(2)),
          let day = Int(string.suffix(2)),
          bytes.enumerated().allSatisfy({ [4, 7].contains($0.offset) || (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0.element) })
    else {
      return nil
    }
    self.init(year: year, month: month, day: day)
  }

  /// The date as `YYYY-MM-DD`.
  public var rawValue: String {
    func pad(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
    return "\(year)-\(pad(month))-\(pad(day))"
  }

  public var description: String {
    rawValue
  }

  public static func < (lhs: MarketDay, rhs: MarketDay) -> Bool {
    (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
  }

  /// Decodes a `YYYY-MM-DD` string.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not a real `YYYY-MM-DD` date.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let string = try container.decode(String.self)
    guard let day = MarketDay(string) else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a YYYY-MM-DD date: \(string)")
    }
    self = day
  }

  /// Encodes as a `YYYY-MM-DD` string.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(rawValue)
  }
}
