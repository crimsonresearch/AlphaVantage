//
//  NumberedTimeSeries.swift
//
//  The forex and crypto series share one shape: `Meta Data` with numbered keys (`2. From Symbol`) and one
//  `Time Series …` object keyed by timestamp, whose fields are numbered too (`1. open`). This reads that shape
//  strictly, so the models only map labels.
//

import Foundation

struct NumberedTimeSeries {
  /// Metadata by label, numbers removed: `From Symbol` → `EUR`.
  var metadata: [String: String]
  /// Data points, latest first, each with its fields by label: `open` → `1.06990`.
  let rows: [(timestamp: String, fields: [String: String])]

  /// Parses a response.
  ///
  /// - Parameters:
  ///   - data: The response body.
  ///   - seriesPrefix: The start of the series key, for example `Time Series FX (`.
  ///   - fields: The fields every data point must have, exactly, by label.
  /// - Throws: `DecodingError` if a key isn't numbered, there isn't exactly one series object starting with
  ///   `seriesPrefix`, a timestamp is malformed, or a data point's fields differ from `fields`.
  init(data: Data, seriesPrefix: String, fields: Set<String>) throws {
    let raw = try JSONDecoder().decode(Raw.self, from: data)
    var metadata: [String: String] = [:]
    for (key, value) in raw.metadata {
      try metadata[Self.label(key)] = value.string
    }
    let seriesKeys = raw.series.keys.filter { $0.hasPrefix(seriesPrefix) }
    guard seriesKeys.count == 1, let seriesKey = seriesKeys.first, let series = raw.series[seriesKey] else {
      throw Self.corrupted("Expected one series starting with \(seriesPrefix), found \(seriesKeys.sorted())")
    }
    var rows: [(timestamp: String, fields: [String: String])] = []
    rows.reserveCapacity(series.count)
    for (timestamp, values) in series {
      guard MarketDate.isTimestamp(timestamp) else {
        throw Self.corrupted("Not a timestamp: \(timestamp)")
      }
      var labeled: [String: String] = [:]
      for (key, value) in values {
        try labeled[Self.label(key)] = value.string
      }
      guard Set(labeled.keys) == fields else {
        throw Self.corrupted("\(timestamp) has fields \(labeled.keys.sorted()), expected \(fields.sorted())")
      }
      rows.append((timestamp, labeled))
    }
    rows.sort { $0.timestamp > $1.timestamp }
    self.metadata = metadata
    self.rows = rows
  }

  /// Removes and returns the metadata value labeled `label`.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if there is none or it is empty.
  mutating func take(_ label: String) throws -> String {
    guard let value = metadata.removeValue(forKey: label), !value.isEmpty else {
      throw Self.corrupted("Meta Data has no \(label)")
    }
    return value
  }

  /// Takes `Last Refreshed`, requiring a timestamp.
  mutating func takeLastRefreshed() throws -> String {
    let value = try take("Last Refreshed")
    guard MarketDate.isTimestamp(value) else {
      throw Self.corrupted("Last Refreshed is not a timestamp: \(value)")
    }
    return value
  }

  /// Takes `Time Zone`, requiring a known zone identifier.
  mutating func takeTimeZone() throws -> TimeZone {
    let name = try take("Time Zone")
    guard let zone = TimeZone(identifier: name) else {
      throw Self.corrupted("Unknown time zone \(name)")
    }
    return zone
  }

  /// Takes `Output Size` if present: `Compact` or `Full`.
  mutating func takeOutputSize() throws -> OutputSize? {
    guard let value = metadata.removeValue(forKey: "Output Size") else {
      return nil
    }
    guard let size = OutputSize(rawValue: value.lowercased()) else {
      throw Self.corrupted("Unknown output size \(value)")
    }
    return size
  }

  /// Parses `string` as a number.
  ///
  /// - Throws: `DecodingError.dataCorrupted` naming `field` and `timestamp` if it isn't one.
  static func decimal(_ string: String?, field: String, timestamp: String) throws -> Decimal {
    guard let string, let value = NumberString.decimal(string) else {
      throw corrupted("\(timestamp) \(field) is not a number: \(string ?? "nil")")
    }
    return value
  }

  /// `2. From Symbol` → `From Symbol`.
  private static func label(_ key: String) throws -> String {
    guard let match = key.wholeMatch(of: /\d+[a-z]?\. (.+)/) else {
      throw corrupted("Key is not numbered: \(key)")
    }
    return String(match.1)
  }

  static func corrupted(_ message: String) -> DecodingError {
    .dataCorrupted(.init(codingPath: [], debugDescription: message))
  }

  /// The response as sent: metadata, and every other top-level object as a candidate series.
  private struct Raw: Decodable {
    let metadata: [String: Scalar]
    let series: [String: [String: [String: Scalar]]]

    init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: Key.self)
      self.metadata = try container.decode([String: Scalar].self, forKey: Key("Meta Data"))
      var series: [String: [String: [String: Scalar]]] = [:]
      for key in container.allKeys where key.stringValue != "Meta Data" {
        series[key.stringValue] = try container.decode([String: [String: Scalar]].self, forKey: key)
      }
      self.series = series
    }
  }

  /// A string, or a number Alpha Vantage sent unquoted (crypto intraday volume), as its text.
  private struct Scalar: Decodable {
    let string: String

    init(from decoder: any Decoder) throws {
      let container = try decoder.singleValueContainer()
      if let string = try? container.decode(String.self) {
        self.string = string
      } else if let integer = try? container.decode(Int64.self) {
        self.string = String(integer)
      } else {
        self.string = try String(container.decode(Double.self))
      }
    }
  }

  private struct Key: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init(_ string: String) {
      self.stringValue = string
    }

    init?(stringValue: String) {
      self.stringValue = stringValue
    }

    init?(intValue: Int) {
      nil
    }
  }
}
