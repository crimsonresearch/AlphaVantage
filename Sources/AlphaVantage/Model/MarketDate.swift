//
//  MarketDate.swift
//
//  Parses Alpha Vantage timestamps in the market's time zone rather than the device's.
//

import Foundation

/// Parsing for Alpha Vantage dates (`yyyy-MM-dd`) and timestamps (`yyyy-MM-dd HH:mm:ss`).
///
/// Alpha Vantage reports times in the market's local time zone, which the response metadata names
/// (for example `US/Eastern`). Parsing in the device's time zone would give the wrong instant.
enum MarketDate {
  /// Zone Alpha Vantage uses for US market data, and the fallback when a response names an unknown zone.
  static let defaultTimeZone = TimeZone(identifier: "US/Eastern") ?? TimeZone(identifier: "America/New_York") ?? .gmt

  /// Resolves a time zone name from response metadata, falling back to ``defaultTimeZone``.
  static func timeZone(named identifier: String) -> TimeZone {
    TimeZone(identifier: identifier) ?? defaultTimeZone
  }

  /// Parses a time zone as Alpha Vantage writes it in search results: a fixed UTC offset such as
  /// `UTC-05`, `UTC+01`, `UTC+5.5` or `UTC+05:30`, or a named zone such as `US/Eastern`.
  ///
  /// Offsets are fixed and do not follow daylight saving time.
  ///
  /// - Returns: `nil` if the value is not a recognised offset or zone name.
  static func timeZone(fromOffset string: String) -> TimeZone? {
    let value = string.trimmingCharacters(in: .whitespaces)
    guard let match = value.wholeMatch(of: /(?i:UTC|GMT)(?:([+-])(\d{1,2})(?:([.:])(\d{1,2}))?)?/) else {
      return TimeZone(identifier: value)
    }
    guard let sign = match.1, let hoursText = match.2, let hours = Int(hoursText) else {
      return TimeZone(secondsFromGMT: 0) // Bare "UTC".
    }
    var minutes = 0
    if let separator = match.3, let fractionText = match.4 {
      if separator == "." {
        // Decimal hours: "5.5" is 5 hours 30 minutes.
        guard let fraction = Double("0.\(fractionText)") else { return nil }
        minutes = Int((fraction * 60).rounded())
      } else {
        guard let parsed = Int(fractionText), parsed < 60 else { return nil }
        minutes = parsed
      }
    }
    guard hours <= 14 else { return nil }
    let seconds = (hours * 3600 + minutes * 60) * (sign == "-" ? -1 : 1)
    return TimeZone(secondsFromGMT: seconds)
  }

  /// Whether `string` is `YYYY-MM-DD`, `YYYY-MM-DD HH:MM` or `YYYY-MM-DD HH:MM:SS` with a real date and time.
  static func isTimestamp(_ string: String) -> Bool {
    let parts = string.split(separator: " ", omittingEmptySubsequences: false)
    guard (1 ... 2).contains(parts.count), MarketDay(String(parts[0])) != nil else {
      return false
    }
    guard parts.count == 2 else {
      return true
    }
    let time = parts[1].split(separator: ":", omittingEmptySubsequences: false)
    guard (2 ... 3).contains(time.count), time.allSatisfy({ $0.utf8.count == 2 && $0.allSatisfy(\.isASCII) && $0.allSatisfy(\.isNumber) }) else {
      return false
    }
    let numbers = time.compactMap { Int($0) }
    return numbers.count == time.count && numbers[0] < 24 && numbers.dropFirst().allSatisfy { $0 < 60 }
  }

  /// Parses `string` as `yyyy-MM-dd HH:mm:ss.SSS`, `yyyy-MM-dd HH:mm:ss`, `yyyy-MM-dd HH:mm` or `yyyy-MM-dd` in `timeZone`.
  ///
  /// A date without a time is midnight at the start of that day in `timeZone`.
  static func date(from string: String, in timeZone: TimeZone) -> Date? {
    for format in ["yyyy-MM-dd HH:mm:ss.SSS", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "yyyy-MM-dd"] {
      let formatter = DateFormatter()
      formatter.locale = Locale(identifier: "en_US_POSIX")
      formatter.calendar = Calendar(identifier: .gregorian)
      formatter.timeZone = timeZone
      formatter.dateFormat = format
      if let date = formatter.date(from: string) {
        return date
      }
    }
    return nil
  }
}

extension KeyedDecodingContainer {
  /// Decodes an Alpha Vantage date string at `key`, interpreted in `timeZone`.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not a recognised date.
  func decodeMarketDate(forKey key: Key, in timeZone: TimeZone) throws -> Date {
    let string = try decode(String.self, forKey: key)
    guard let date = MarketDate.date(from: string, in: timeZone) else {
      throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not a date: \(string)")
    }
    return date
  }
}
