//
//  KeyedDecodingContainer+Numbers.swift
//
//  Alpha Vantage sends numbers as strings ("224.4400", "0.2501%"). These decode them strictly:
//  the whole string must be a number, so "12abc" or "1.2.3" fail instead of decoding as 12 or 1.2.
//

import Foundation

enum NumberString {
  private static let posix = Locale(identifier: "en_US_POSIX")

  /// Parses a plain decimal string, or returns `nil` if any part of it is not a number.
  ///
  /// Accepts an optional sign and digits with an optional fraction; no exponent, spaces or symbols.
  static func decimal(_ string: String) -> Decimal? {
    // A byte scan rather than a regex: this runs for every number in a response.
    var bytes = string.utf8[...]
    if let first = bytes.first, first == UInt8(ascii: "+") || first == UInt8(ascii: "-") {
      bytes = bytes.dropFirst()
    }
    var digits = 0
    var dots = 0
    for byte in bytes {
      switch byte {
      case UInt8(ascii: "0") ... UInt8(ascii: "9"): digits += 1
      case UInt8(ascii: "."): dots += 1
      default: return nil
      }
    }
    guard digits > 0, dots <= 1 else { return nil }
    return Decimal(string: string, locale: posix)
  }

  /// Parses a whole, non-negative count that may carry a zero fraction, such as `"25.0000"`.
  ///
  /// - Returns: `nil` unless the string is a number with no non-zero fraction, from `0` to `Int.max`.
  static func count(_ string: String) -> Int? {
    guard let value = decimal(string), value >= 0, value <= Decimal(Int.max) else {
      return nil
    }
    var rounded = Decimal()
    var input = value
    NSDecimalRound(&rounded, &input, 0, .plain)
    guard rounded == value else {
      return nil
    }
    return Int(exactly: NSDecimalNumber(decimal: rounded).int64Value)
  }

  /// Parses a percentage such as `"0.2501%"` into percentage points (`0.2501`).
  /// The trailing `%` is required.
  static func percentagePoints(_ string: String) -> Decimal? {
    guard string.hasSuffix("%") else { return nil }
    return decimal(String(string.dropLast()))
  }
}

extension Decimal {
  /// The nearest `Double`. For non-currency values such as percentages and scores.
  ///
  /// Converts through the decimal string, because `NSDecimalNumber.doubleValue` is not correctly
  /// rounded (`0.002501` would not equal the literal `0.002501`).
  var doubleValue: Double {
    Double(description) ?? NSDecimalNumber(decimal: self).doubleValue
  }
}

extension KeyedDecodingContainer {
  /// Decodes the value at `key` from Alpha Vantage's string form with `parse`, or, when it isn't a string, as `T`
  /// itself: the form the model's synthesized `encode(to:)` writes. That lets every model decode what it encodes.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the string is rejected by `parse`, or any error decoding `T`.
  func decodeString<T: Decodable>(_: T.Type, forKey key: Key, expected: String, _ parse: (String) -> T?) throws -> T {
    let string: String
    do {
      string = try decode(String.self, forKey: key)
    } catch DecodingError.typeMismatch {
      return try decode(T.self, forKey: key)
    }
    guard let value = parse(string) else {
      throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not \(expected): \(string)")
    }
    return value
  }

  /// Decodes a number sent as a string at `key`.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not entirely a number.
  func decodeDecimalString(forKey key: Key) throws -> Decimal {
    try decodeString(Decimal.self, forKey: key, expected: "a number", NumberString.decimal)
  }

  /// Decodes an integer sent as a string at `key`.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not entirely an integer.
  func decodeInt64String(forKey key: Key) throws -> Int64 {
    try decodeString(Int64.self, forKey: key, expected: "an integer") { Int64($0) }
  }

  /// Decodes an optional number sent as a string at `key`.
  ///
  /// - Returns: `nil` if the key is missing, `null` or an empty string.
  /// - Throws: `DecodingError.dataCorrupted` if a non-empty value is not entirely a number.
  func decodeOptionalDecimalString(forKey key: Key) throws -> Decimal? {
    guard contains(key), try !decodeNil(forKey: key) else {
      return nil
    }
    if (try? decode(String.self, forKey: key)) == "" {
      return nil
    }
    return try decodeDecimalString(forKey: key)
  }

  /// Decodes a non-currency number sent as a string at `key`, such as a score, as a `Double`.
  /// Currency values must use ``decodeDecimalString(forKey:)``.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not entirely a number.
  func decodeDoubleString(forKey key: Key) throws -> Double {
    try decodeDecimalString(forKey: key).doubleValue
  }

  /// Decodes a percentage such as `"0.2501%"` at `key` into percentage points (`0.2501`).
  ///
  /// - Throws: `DecodingError.dataCorrupted` if the value is not a number followed by `%`.
  func decodePercentagePointsString(forKey key: Key) throws -> Decimal {
    try decodeString(Decimal.self, forKey: key, expected: "a percentage", NumberString.percentagePoints)
  }

  /// Decodes a string at `key` with `parse`, or returns `nil` if Alpha Vantage has no value for it.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if there is a value and `parse` rejects it.
  func decodeAvailable<T>(forKey key: Key, _ parse: (String) -> T?) throws -> T? {
    guard let string = try decodeIfPresent(String.self, forKey: key), !["", "n/a", "None", "-"].contains(string) else {
      return nil
    }
    guard let value = parse(string) else {
      throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not a valid \(T.self): \(string)")
    }
    return value
  }
}
