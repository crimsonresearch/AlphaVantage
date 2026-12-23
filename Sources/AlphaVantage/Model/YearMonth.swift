//
//  YearMonth.swift
//

import Foundation

/// A calendar month, sent to Alpha Vantage in `YYYY-MM` format (for example `2009-01`).
public struct YearMonth: Hashable, Sendable, Comparable {
  /// Four-digit year.
  public let year: Int
  /// Month, `1` through `12`.
  public let month: Int

  /// Creates a month.
  ///
  /// - Parameters:
  ///   - year: Four-digit year, `1000` through `9999`.
  ///   - month: Month, `1` through `12`.
  /// - Returns: `nil` if either value is out of range.
  public init?(year: Int, month: Int) {
    guard (1000 ... 9999).contains(year), (1 ... 12).contains(month) else {
      return nil
    }
    self.year = year
    self.month = month
  }

  /// The value in `YYYY-MM` format.
  public var rawValue: String {
    "\(year)-\(month < 10 ? "0" : "")\(month)"
  }

  public static func < (lhs: YearMonth, rhs: YearMonth) -> Bool {
    (lhs.year, lhs.month) < (rhs.year, rhs.month)
  }
}

extension YearMonth: CustomStringConvertible {
  public var description: String {
    rawValue
  }
}
