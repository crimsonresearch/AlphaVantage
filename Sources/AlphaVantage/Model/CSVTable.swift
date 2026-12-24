//
//  CSVTable.swift
//
//  A few Alpha Vantage endpoints (LISTING_STATUS, EARNINGS_CALENDAR, IPO_CALENDAR) only answer in CSV.
//  This parses that CSV (RFC 4180: quoted fields, doubled quotes, CRLF or LF line ends) into rows keyed by
//  column name, strictly: a missing column, a ragged row or an unterminated quote throws.
//

import Foundation

struct CSVTable {
  /// Column names from the header row.
  let columns: [String]
  /// Data rows, each with exactly one field per column.
  let rows: [Row]

  /// One data row; fields are looked up by column name.
  struct Row {
    /// The row's position among the data rows, from `0`, for error messages.
    let index: Int
    fileprivate let fields: [String]
    fileprivate let columnIndex: [String: Int]

    /// The field in `column`, exactly as sent (quotes removed).
    ///
    /// - Throws: `DecodingError.keyNotFound` if the table has no such column. ``CSVTable/init(data:requiredColumns:)``
    ///   checks required columns up front, so this only throws for a column that wasn't listed there.
    func string(_ column: String) throws -> String {
      guard let position = columnIndex[column] else {
        throw DecodingError.keyNotFound(CSVColumnKey(column), .init(codingPath: [], debugDescription: "No CSV column \(column)"))
      }
      return fields[position]
    }

    /// The field in `column`, or `nil` if it is empty or `null`.
    func available(_ column: String) throws -> String? {
      let value = try string(column)
      return value.isEmpty || value == "null" ? nil : value
    }

    /// The field in `column` parsed with `parse`; `nil` if the field is empty or `null`.
    ///
    /// - Throws: `DecodingError.dataCorrupted` if there is a value and `parse` rejects it.
    func available<T>(_ column: String, _ parse: (String) -> T?) throws -> T? {
      guard let value = try available(column) else {
        return nil
      }
      guard let parsed = parse(value) else {
        throw corrupted(column, "Not a valid \(T.self): \(value)")
      }
      return parsed
    }

    /// The field in `column` parsed with `parse`.
    ///
    /// - Throws: `DecodingError.valueNotFound` if the field is empty or `null`, or `.dataCorrupted` if `parse`
    ///   rejects it.
    func required<T>(_ column: String, _ parse: (String) -> T?) throws -> T {
      guard let value = try available(column, parse) else {
        throw DecodingError.valueNotFound(T.self, .init(codingPath: [CSVColumnKey(column)],
                                                        debugDescription: "Row \(index): no value for \(column)"))
      }
      return value
    }

    func corrupted(_ column: String, _ message: String) -> DecodingError {
      .dataCorrupted(.init(codingPath: [CSVColumnKey(column)], debugDescription: "Row \(index): \(message)"))
    }
  }

  /// Parses a CSV body.
  ///
  /// - Parameters:
  ///   - data: The response body.
  ///   - requiredColumns: Columns the header must name, in any order.
  /// - Throws: `AlphaVantageError.errorMessage` or `.information` if the body is an Alpha Vantage notice, either
  ///   as JSON or in the garbled CSV form Alpha Vantage sends for one (each column holding one letter of the
  ///   notice, `I,n,f,o,r,m,a`). Otherwise `DecodingError.dataCorrupted` for a body that isn't UTF-8 CSV, has
  ///   an unterminated quote, lacks a required column, or has a row whose field count differs from the header's.
  init(data: Data, requiredColumns: [String]) throws {
    if let notice = AlphaVantageNotice.error(in: data) {
      throw notice
    }
    guard let text = String(data: data, encoding: .utf8) else {
      throw Self.corrupted("Body is not UTF-8")
    }
    var records = try Self.records(in: text)
    guard !records.isEmpty else {
      throw Self.corrupted("Body has no header row")
    }
    let columns = records.removeFirst()
    let columnIndex = Dictionary(columns.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })
    if let missing = requiredColumns.first(where: { columnIndex[$0] == nil }) {
      throw Self.corrupted("Missing column \(missing); header is \(columns.joined(separator: ","))")
    }
    if let notice = Self.garbledNotice(records.first) {
      throw notice
    }
    var rows: [Row] = []
    rows.reserveCapacity(records.count)
    for (index, fields) in records.enumerated() {
      guard fields.count == columns.count else {
        throw Self.corrupted("Row \(index) has \(fields.count) fields, the header \(columns.count)")
      }
      rows.append(Row(index: index, fields: fields, columnIndex: columnIndex))
    }
    self.columns = columns
    self.rows = rows
  }

  /// Splits `text` into records of fields. Blank lines are skipped.
  private static func records(in text: String) throws -> [[String]] {
    var records: [[String]] = []
    var record: [String] = []
    var field = ""
    var inQuotes = false
    var fieldWasQuoted = false
    var scalars = text.unicodeScalars.makeIterator()
    var pending = scalars.next()

    func endRecord() {
      record.append(field)
      // A line with nothing on it (including the one after the final line end) is not a record.
      if !(record.count == 1 && record[0].isEmpty && !fieldWasQuoted) {
        records.append(record)
      }
      record = []
      field = ""
      fieldWasQuoted = false
    }

    while let scalar = pending {
      pending = scalars.next()
      if inQuotes {
        if scalar == "\"" {
          if pending == "\"" {
            field.unicodeScalars.append("\"")
            pending = scalars.next()
          } else {
            inQuotes = false
          }
        } else {
          field.unicodeScalars.append(scalar)
        }
        continue
      }
      switch scalar {
      case "\"" where field.isEmpty && !fieldWasQuoted:
        inQuotes = true
        fieldWasQuoted = true
      case ",":
        record.append(field)
        field = ""
        fieldWasQuoted = false
      case "\r" where pending == "\n":
        pending = scalars.next()
        endRecord()
      case "\n", "\r":
        endRecord()
      default:
        field.unicodeScalars.append(scalar)
      }
    }
    guard !inQuotes else {
      throw corrupted("Unterminated quoted field")
    }
    if !field.isEmpty || fieldWasQuoted || !record.isEmpty {
      endRecord()
    }
    return records
  }

  /// The notice a garbled first row stands for, or `nil`.
  ///
  /// For a rate-limit or premium notice, Alpha Vantage's CSV endpoints send the header followed by one letter of
  /// the notice key per column, for example `I,n,f,o,r,m,a`. The message itself is lost.
  private static func garbledNotice(_ fields: [String]?) -> AlphaVantageError? {
    guard let fields, fields.count > 1, fields.allSatisfy({ $0.count == 1 }) else {
      return nil
    }
    let letters = fields.joined()
    if "Error Message".hasPrefix(letters) {
      return .errorMessage("Alpha Vantage sent an error notice in place of CSV data")
    }
    if "Information".hasPrefix(letters) || "Note".hasPrefix(letters) {
      return .information("Alpha Vantage sent a notice (such as a rate limit) in place of CSV data")
    }
    return nil
  }

  private static func corrupted(_ message: String) -> DecodingError {
    .dataCorrupted(.init(codingPath: [], debugDescription: message))
  }
}

/// A CSV column name as a coding key, for error paths.
struct CSVColumnKey: CodingKey {
  let stringValue: String
  var intValue: Int? { nil }

  init(_ name: String) {
    self.stringValue = name
  }

  init?(stringValue: String) {
    self.stringValue = stringValue
  }

  init?(intValue: Int) {
    nil
  }
}
