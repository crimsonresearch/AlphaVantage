//
//  MarketTimestamp.swift
//

import Foundation

/// A data point's timestamp as Alpha Vantage writes it in a time series: a trading day (`YYYY-MM-DD`), or a day and a
/// time of day (`YYYY-MM-DD HH:MM` or `YYYY-MM-DD HH:MM:SS`).
///
/// It carries no time zone: the series it belongs to names one (`timeZone`), and ``date(in:)`` turns the timestamp into
/// an instant in that zone. Daily, weekly and monthly bars have only a day; intraday bars also have a time.
///
/// Encodes and decodes as the string Alpha Vantage sent, so `"2026-12-22 20:00"` stays `"2026-12-22 20:00"`.
public struct MarketTimestamp: Hashable, Comparable, Sendable, Codable, CustomStringConvertible, LosslessStringConvertible {
  /// The trading day.
  public let day: MarketDay
  /// Hour of the day, 0–23; `nil` for a day-only timestamp.
  public let hour: Int?
  /// Minute of the hour, 0–59; `nil` for a day-only timestamp.
  public let minute: Int?
  /// Second of the minute, 0–59; `nil` for a day-only timestamp or one written without seconds.
  public let second: Int?

  /// Creates a day-only timestamp.
  ///
  /// - Parameter day: The trading day.
  public init(day: MarketDay) {
    self.day = day
    self.hour = nil
    self.minute = nil
    self.second = nil
  }

  /// Creates a timestamp with a time of day.
  ///
  /// - Parameters:
  ///   - day: The trading day.
  ///   - hour: 0–23.
  ///   - minute: 0–59.
  ///   - second: 0–59, or `nil` for a timestamp written without seconds.
  /// - Returns: `nil` if a component is out of range.
  public init?(day: MarketDay, hour: Int, minute: Int, second: Int? = nil) {
    guard (0 ..< 24).contains(hour), (0 ..< 60).contains(minute), (0 ..< 60).contains(second ?? 0) else {
      return nil
    }
    self.day = day
    self.hour = hour
    self.minute = minute
    self.second = second
  }

  /// Parses `YYYY-MM-DD`, `YYYY-MM-DD HH:MM` or `YYYY-MM-DD HH:MM:SS`.
  ///
  /// - Parameter description: The timestamp.
  /// - Returns: `nil` unless the string is exactly one of those forms, with a real date and time.
  public init?(_ description: String) {
    let parts = description.split(separator: " ", omittingEmptySubsequences: false)
    guard (1 ... 2).contains(parts.count), let day = MarketDay(String(parts[0])) else {
      return nil
    }
    guard parts.count == 2 else {
      self.init(day: day)
      return
    }
    let fields = parts[1].split(separator: ":", omittingEmptySubsequences: false)
    guard (2 ... 3).contains(fields.count),
          fields.allSatisfy({ $0.utf8.count == 2 && $0.utf8.allSatisfy { (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0) } })
    else {
      return nil
    }
    // Two ASCII digits each (checked above).
    let numbers = fields.map { $0.utf8.reduce(0) { $0 * 10 + Int($1 - UInt8(ascii: "0")) } }
    self.init(day: day, hour: numbers[0], minute: numbers[1], second: numbers.count == 3 ? numbers[2] : nil)
  }

  /// Whether the timestamp has a time of day, as intraday bars do.
  public var hasTime: Bool {
    hour != nil
  }

  /// The timestamp as Alpha Vantage writes it.
  public var description: String {
    guard let hour, let minute else {
      return day.rawValue
    }
    func pad(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
    let time = "\(pad(hour)):\(pad(minute))" + (second.map { ":\(pad($0))" } ?? "")
    return "\(day.rawValue) \(time)"
  }

  /// The instant this timestamp names in `timeZone`. A day-only timestamp is the start of that day.
  ///
  /// A time that a daylight-saving change skips (02:30 on the spring-forward day in New York) moves forward by the
  /// length of the gap, as `Calendar` does.
  ///
  /// - Parameter timeZone: The series' time zone.
  /// - Returns: The instant; `nil` only if `Calendar` can't represent it.
  public func date(in timeZone: TimeZone) -> Date? {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    return calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: hour ?? 0,
                                              minute: minute ?? 0, second: second ?? 0))
  }

  /// Orders by day, then time; a day-only timestamp comes before any time on that day.
  public static func < (lhs: MarketTimestamp, rhs: MarketTimestamp) -> Bool {
    if lhs.day != rhs.day {
      return lhs.day < rhs.day
    }
    func seconds(_ value: MarketTimestamp) -> Int {
      value.hour.map { $0 * 3600 + (value.minute ?? 0) * 60 + (value.second ?? 0) } ?? -1
    }
    return seconds(lhs) < seconds(rhs)
  }

  /// Decodes the string form.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if it isn't a timestamp.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let string = try container.decode(String.self)
    guard let value = MarketTimestamp(string) else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a timestamp: \(string)")
    }
    self = value
  }

  /// Encodes the string form.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(description)
  }
}
