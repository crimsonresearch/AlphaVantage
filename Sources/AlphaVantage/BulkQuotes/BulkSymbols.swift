//
//  BulkSymbols.swift
//
//  Shared by the REALTIME_BULK_* endpoints, which take up to 100 comma-separated symbols and
//  return `{ "data": [...] }`.
//

import Foundation

enum BulkSymbols {
  /// Most symbols Alpha Vantage accepts per bulk request. It silently ignores any beyond this.
  static let maximum = 100

  /// Validates `symbols` and joins them into the `symbol` query value.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 100 symbols. Surrounding whitespace is trimmed.
  ///   - function: The endpoint, used in error messages.
  /// - Returns: The symbols joined with commas.
  /// - Throws: `AlphaVantageError.invalid` if the list is empty, has more than 100 symbols, or contains an
  ///   empty symbol or one with a comma.
  static func queryValue(_ symbols: [String], for function: Function) throws -> String {
    let trimmed = symbols.map { $0.trimmingCharacters(in: .whitespaces) }
    guard !trimmed.isEmpty else {
      throw AlphaVantageError.invalid("\(function.rawValue) needs at least one symbol")
    }
    guard trimmed.count <= maximum else {
      throw AlphaVantageError.invalid("\(function.rawValue) accepts at most \(maximum) symbols, got \(trimmed.count)")
    }
    if let bad = trimmed.first(where: { $0.isEmpty || $0.contains(",") }) {
      throw AlphaVantageError.invalid("Invalid symbol \"\(bad)\"")
    }
    return trimmed.joined(separator: ",")
  }
}

/// The `{ "data": [...] }` envelope of the bulk endpoints. Demo responses also carry `endpoint` and `message`.
struct BulkDataResponse<Element: Decodable>: Decodable {
  let data: [Element]
}
