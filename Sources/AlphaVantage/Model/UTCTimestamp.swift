//
//  UTCTimestamp.swift
//

import Foundation

/// `YYYY-MM-DD HH:MM:SS` timestamps, read and written as UTC.
enum UTCTimestamp {
  private static let utc = TimeZone(identifier: "UTC") ?? .gmt

  /// Parses `YYYY-MM-DD HH:MM:SS` as UTC, or returns `nil` unless the string is exactly that and a real time.
  static func date(from string: String) -> Date? {
    let parts = string.split(separator: " ", omittingEmptySubsequences: false)
    guard parts.count == 2, let day = MarketDay(String(parts[0])) else {
      return nil
    }
    let time = Array(parts[1].utf8)
    guard time.count == 8, time[2] == UInt8(ascii: ":"), time[5] == UInt8(ascii: ":"),
          time.enumerated().allSatisfy({ [2, 5].contains($0.offset) || (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0.element) })
    else {
      return nil
    }
    // Every byte but the colons is an ASCII digit (checked above).
    func number(_ range: Range<Int>) -> Int { time[range].reduce(0) { $0 * 10 + Int($1 - UInt8(ascii: "0")) } }
    let hour = number(0 ..< 2), minute = number(3 ..< 5), second = number(6 ..< 8)
    guard (0 ..< 24).contains(hour), (0 ..< 60).contains(minute), (0 ..< 60).contains(second) else {
      return nil
    }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = utc
    return calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day,
                                              hour: hour, minute: minute, second: second))
  }

  /// Formats `date` in UTC as `YYYY-MM-DD HH:MM:SS`.
  static func string(from date: Date) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = utc
    let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
    func pad(_ value: Int?) -> String {
      let value = value ?? 0
      return value < 10 ? "0\(value)" : "\(value)"
    }
    return "\(parts.year ?? 0)-\(pad(parts.month))-\(pad(parts.day)) \(pad(parts.hour)):\(pad(parts.minute)):\(pad(parts.second))"
  }
}
