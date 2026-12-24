//
//  AnalyticsResult.swift
//

import Foundation

/// A JSON value from an analytics result, kept exactly as received.
///
/// Alpha Vantage documents the analytics metrics but not the shape of every result, so results are stored
/// generically; ``AnalyticsFixedWindow`` has typed accessors for the shapes confirmed from real responses.
public indirect enum AnalyticsValue: Codable, Hashable, Sendable {
  case number(Double)
  case string(String)
  case bool(Bool)
  case array([AnalyticsValue])
  case object([String: AnalyticsValue])
  case null

  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    if container.decodeNil() {
      self = .null
    } else if let value = try? container.decode(Bool.self) {
      self = .bool(value)
    } else if let value = try? container.decode(Double.self) {
      self = .number(value)
    } else if let value = try? container.decode(String.self) {
      self = .string(value)
    } else if let value = try? container.decode([AnalyticsValue].self) {
      self = .array(value)
    } else {
      self = try .object(container.decode([String: AnalyticsValue].self))
    }
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .number(let value): try container.encode(value)
    case .string(let value): try container.encode(value)
    case .bool(let value): try container.encode(value)
    case .array(let value): try container.encode(value)
    case .object(let value): try container.encode(value)
    case .null: try container.encodeNil()
    }
  }

  /// The number, if this is one.
  public var number: Double? {
    if case .number(let value) = self { value } else { nil }
  }

  /// The string, if this is one.
  public var string: String? {
    if case .string(let value) = self { value } else { nil }
  }

  /// The elements, if this is an array.
  public var array: [AnalyticsValue]? {
    if case .array(let value) = self { value } else { nil }
  }

  /// The members, if this is an object.
  public var object: [String: AnalyticsValue]? {
    if case .object(let value) = self { value } else { nil }
  }
}

/// A symmetric matrix result, such as `CORRELATION` or `COVARIANCE`, sent as its lower triangle.
public struct AnalyticsMatrix: Hashable, Sendable {
  /// Symbols, in row and column order.
  public let symbols: [String]
  /// Lower triangle: row `i` has `i + 1` values, for columns `0...i`.
  public let lowerTriangle: [[Double]]

  /// Creates a matrix from its lower triangle.
  ///
  /// - Parameters:
  ///   - symbols: Symbols in row order.
  ///   - lowerTriangle: Row `i` with `i + 1` values.
  /// - Returns: `nil` unless the triangle has one row per symbol, with row `i` of length `i + 1`.
  public init?(symbols: [String], lowerTriangle: [[Double]]) {
    guard lowerTriangle.count == symbols.count,
          lowerTriangle.enumerated().allSatisfy({ $0.element.count == $0.offset + 1 })
    else {
      return nil
    }
    self.symbols = symbols
    self.lowerTriangle = lowerTriangle
  }

  /// The value between two symbols, in either order.
  ///
  /// - Parameters:
  ///   - first: One symbol.
  ///   - second: The other symbol.
  /// - Returns: The value, or `nil` if either symbol is not in the matrix.
  public func value(_ first: String, _ second: String) -> Double? {
    guard let row = symbols.firstIndex(of: first), let column = symbols.firstIndex(of: second) else {
      return nil
    }
    return row >= column ? lowerTriangle[row][column] : lowerTriangle[column][row]
  }
}

/// `meta_data` of an analytics result.
public struct AnalyticsMetadata: Codable, Hashable, Sendable {
  /// Symbols analysed, as Alpha Vantage returns them. The order may differ from the request.
  public let symbols: [String]
  /// First data point used, as sent (for example `2023-07-03`, the first trading day in the range).
  public let minDate: String
  /// Last data point used, as sent.
  public let maxDate: String
  /// Price used, as sent (for example `Close`).
  public let ohlc: String
  /// Interval, as sent (for example `DAILY`).
  public let interval: String
  /// Window size, for sliding-window analytics; `nil` for fixed-window analytics.
  public let windowSize: Int?

  /// Creates metadata.
  ///
  /// - Parameters:
  ///   - symbols: Symbols analysed.
  ///   - minDate: First data point.
  ///   - maxDate: Last data point.
  ///   - ohlc: Price used.
  ///   - interval: Interval.
  ///   - windowSize: Window size, for sliding-window analytics.
  public init(symbols: [String], minDate: String, maxDate: String, ohlc: String, interval: String, windowSize: Int? = nil) {
    self.symbols = symbols
    self.minDate = minDate
    self.maxDate = maxDate
    self.ohlc = ohlc
    self.interval = interval
    self.windowSize = windowSize
  }

  /// Decodes metadata; `symbols` arrives comma-separated.
  ///
  /// - Throws: `DecodingError` if a field is missing.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbols = try container.decode(String.self, forKey: .symbols).split(separator: ",").map(String.init)
    self.minDate = try container.decode(String.self, forKey: .minDate)
    self.maxDate = try container.decode(String.self, forKey: .maxDate)
    self.ohlc = try container.decode(String.self, forKey: .ohlc)
    self.interval = try container.decode(String.self, forKey: .interval)
    self.windowSize = try container.decodeIfPresent(Int.self, forKey: .windowSize)
  }

  /// Encodes in Alpha Vantage's shape.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(symbols.joined(separator: ","), forKey: .symbols)
    try container.encode(minDate, forKey: .minDate)
    try container.encode(maxDate, forKey: .maxDate)
    try container.encode(ohlc, forKey: .ohlc)
    try container.encode(interval, forKey: .interval)
    try container.encodeIfPresent(windowSize, forKey: .windowSize)
  }

  private enum CodingKeys: String, CodingKey {
    case symbols
    case minDate = "min_dt"
    case maxDate = "max_dt"
    case ohlc
    case interval
    case windowSize = "window_size"
  }
}

enum AnalyticsLookup {
  /// Finds a calculation's result. Alpha Vantage upper-cases keys (`STDDEV(annualized=True)` comes back as
  /// `STDDEV(ANNUALIZED=TRUE)`), so the full name and then the base name are matched ignoring case.
  static func result(in calculations: [String: AnalyticsValue], for calculation: AnalyticsCalculation) -> AnalyticsValue? {
    for name in [calculation.rawValue, calculation.name] {
      if let exact = calculations[name] { return exact }
      if let match = calculations.first(where: { $0.key.caseInsensitiveCompare(name) == .orderedSame }) { return match.value }
    }
    return nil
  }
}

/// Analytics over a fixed window, from `ANALYTICS_FIXED_WINDOW`.
public struct AnalyticsFixedWindow: Codable, Hashable, Sendable {
  /// What was analysed.
  public let metadata: AnalyticsMetadata
  /// Each result in `payload.RETURNS_CALCULATIONS`, keyed as Alpha Vantage names it, kept as received.
  public let calculations: [String: AnalyticsValue]

  /// Creates a result.
  ///
  /// - Parameters:
  ///   - metadata: What was analysed.
  ///   - calculations: Results keyed by name.
  public init(metadata: AnalyticsMetadata, calculations: [String: AnalyticsValue]) {
    self.metadata = metadata
    self.calculations = calculations
  }

  /// The raw result for a calculation, found by its full name (`STDDEV(annualized=True)`) or base name
  /// (`STDDEV`), ignoring case.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: The result as received, or `nil` if the response has none.
  public func result(for calculation: AnalyticsCalculation) -> AnalyticsValue? {
    AnalyticsLookup.result(in: calculations, for: calculation)
  }

  /// A per-symbol result, such as `MEAN` or `STDDEV`: symbol to value.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: Symbol to value, or `nil` if the result is missing or not an object of numbers.
  public func values(for calculation: AnalyticsCalculation) -> [String: Double]? {
    guard let object = result(for: calculation)?.object else { return nil }
    var values: [String: Double] = [:]
    for (symbol, value) in object {
      guard let number = value.number else { return nil }
      values[symbol] = number
    }
    return values
  }

  /// A matrix result, such as `CORRELATION`: `{"index": [...], "<name>": [[...]]}` with a lower triangle.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: The matrix, or `nil` if the result is missing or not that shape.
  public func matrix(for calculation: AnalyticsCalculation) -> AnalyticsMatrix? {
    guard let object = result(for: calculation)?.object,
          let index = object["index"]?.array?.compactMap(\.string),
          let rows = object.first(where: { $0.key != "index" })?.value.array
    else {
      return nil
    }
    let triangle = rows.map { $0.array?.compactMap(\.number) ?? [] }
    guard triangle.count == rows.count, zip(triangle, rows).allSatisfy({ $0.count == ($1.array?.count ?? -1) }) else {
      return nil
    }
    return AnalyticsMatrix(symbols: index, lowerTriangle: triangle)
  }

  /// Decodes a response.
  ///
  /// - Throws: `DecodingError` if `meta_data` or `payload.RETURNS_CALCULATIONS` is missing.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.metadata = try container.decode(AnalyticsMetadata.self, forKey: .metadata)
    let payload = try container.nestedContainer(keyedBy: PayloadKeys.self, forKey: .payload)
    self.calculations = try payload.decode([String: AnalyticsValue].self, forKey: .returnsCalculations)
  }

  /// Encodes in Alpha Vantage's shape.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(metadata, forKey: .metadata)
    var payload = container.nestedContainer(keyedBy: PayloadKeys.self, forKey: .payload)
    try payload.encode(calculations, forKey: .returnsCalculations)
  }

  private enum CodingKeys: String, CodingKey {
    case metadata = "meta_data"
    case payload
  }

  private enum PayloadKeys: String, CodingKey {
    case returnsCalculations = "RETURNS_CALCULATIONS"
  }
}
