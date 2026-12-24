//
//  AnalyticsSlidingWindow.swift
//

import Foundation

/// Analytics over sliding windows, from `ANALYTICS_SLIDING_WINDOW`.
///
/// Each calculation's result holds a running series (`RUNNING_MEAN`, `RUNNING_STDDEV`, ...: symbol to date to
/// value), `window_start` (each date to the first date of its window) and, for metrics with options, `params`.
public struct AnalyticsSlidingWindow: Codable, Hashable, Sendable {
  /// What was analysed, including ``AnalyticsMetadata/windowSize``.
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

  /// The raw result for a calculation, found by its full or base name, ignoring case.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: The result as received, or `nil` if the response has none.
  public func result(for calculation: AnalyticsCalculation) -> AnalyticsValue? {
    AnalyticsLookup.result(in: calculations, for: calculation)
  }

  /// The running series for a per-symbol calculation such as `MEAN` or `STDDEV`.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: Symbol to window end date to value, or `nil` if the result is missing or not that shape. Dates
  ///   are kept as sent (`YYYY-MM-DD` for daily intervals).
  public func runningValues(for calculation: AnalyticsCalculation) -> [String: [String: Double]]? {
    guard let object = result(for: calculation)?.object,
          let running = object.first(where: { $0.key.uppercased().hasPrefix("RUNNING_") })?.value.object
    else {
      return nil
    }
    var series: [String: [String: Double]] = [:]
    for (symbol, values) in running {
      guard let points = values.object else { return nil }
      var numbers: [String: Double] = [:]
      for (date, value) in points {
        guard let number = value.number else { return nil }
        numbers[date] = number
      }
      series[symbol] = numbers
    }
    return series
  }

  /// The start of each window for a calculation: window end date to window start date, as sent.
  ///
  /// - Parameter calculation: The calculation requested.
  /// - Returns: The window starts, or `nil` if the result has none.
  public func windowStarts(for calculation: AnalyticsCalculation) -> [String: String]? {
    guard let starts = result(for: calculation)?.object?["window_start"]?.object else { return nil }
    var result: [String: String] = [:]
    for (end, start) in starts {
      guard let start = start.string else { return nil }
      result[end] = start
    }
    return result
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
