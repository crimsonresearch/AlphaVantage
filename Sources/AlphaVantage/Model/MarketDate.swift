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
  /// Zone Alpha Vantage uses for US market data whose responses don't name one, such as bulk quotes.
  static let defaultTimeZone = TimeZone(identifier: "US/Eastern") ?? TimeZone(identifier: "America/New_York") ?? .gmt

  /// Resolves a time zone name from response metadata.
  ///
  /// Alpha Vantage writes names such as `US/Eastern`, `UTC`, and sometimes `US/Eastern Time`; a trailing ` Time` is
  /// ignored.
  ///
  /// - Returns: `nil` for a name that isn't a known zone. Callers throw rather than guess, because a wrong zone shifts
  ///   every timestamp.
  static func timeZone(named name: String) -> TimeZone? {
    let trimmed = name.hasSuffix(" Time") ? String(name.dropLast(" Time".count)) : name
    return TimeZone(identifier: trimmed)
  }

  /// Parses a timestamp that names its own time zone, `YYYY-MM-DD HH:MM[:SS] <zone>`, for example
  /// `2026-11-23 16:15:59 US/Eastern` or `2026-12-18 00:01 UTC`.
  ///
  /// - Returns: The instant, or `nil` unless the string is exactly that, with a real date and time and a known zone.
  static func zonedDate(from string: String) -> Date? {
    let parts = string.split(separator: " ", omittingEmptySubsequences: false)
    guard parts.count == 3, let timestamp = MarketTimestamp("\(parts[0]) \(parts[1])"), timestamp.hasTime,
          let timeZone = timeZone(named: String(parts[2]))
    else {
      return nil
    }
    return timestamp.date(in: timeZone)
  }

  /// Formats `date` as `YYYY-MM-DD HH:MM:SS UTC`, which ``zonedDate(from:)`` reads back.
  static func zonedString(from date: Date) -> String {
    UTCTimestamp.string(from: date) + " UTC"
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
    try decodeString(Date.self, forKey: key, expected: "a date") { MarketDate.date(from: $0, in: timeZone) }
  }
}
