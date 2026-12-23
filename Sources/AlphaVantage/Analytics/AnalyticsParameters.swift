//
//  AnalyticsParameters.swift
//
//  Parameters shared by ANALYTICS_FIXED_WINDOW and ANALYTICS_SLIDING_WINDOW. These endpoints use upper-case
//  parameter names (SYMBOLS, RANGE, INTERVAL, OHLC, CALCULATIONS).
//

import Foundation

/// Time between data points for the analytics endpoints.
public enum AnalyticsInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case oneMinute = "1min"
  case fiveMinutes = "5min"
  case fifteenMinutes = "15min"
  case thirtyMinutes = "30min"
  case sixtyMinutes = "60min"
  case daily = "DAILY"
  case weekly = "WEEKLY"
  case monthly = "MONTHLY"

  /// `true` for the minute intervals.
  public var isIntraday: Bool {
    switch self {
    case .oneMinute, .fiveMinutes, .fifteenMinutes, .thirtyMinutes, .sixtyMinutes: true
    case .daily, .weekly, .monthly: false
    }
  }
}

/// Which price the analytics are calculated on.
public enum AnalyticsOHLC: String, Codable, Hashable, CaseIterable, Sendable {
  case open
  case high
  case low
  case close
}

/// The `RANGE` of data the analytics cover. Sent as one `RANGE` parameter, or two for a start and end.
public enum AnalyticsRange: Hashable, Sendable {
  /// Unit for a trailing range.
  public enum Unit: String, Hashable, Sendable, CaseIterable {
    case minute
    case hour
    case day
    case week
    case month
    case year
  }

  /// The whole history.
  case full
  /// The last `count` units back from now, for example 6 months. `minute` and `hour` are for intraday intervals.
  case trailing(Int, Unit)
  /// From `start` to `end`; without `end`, to the last trading day.
  case dates(from: MarketDay, to: MarketDay? = nil)
  /// One calendar month (`YYYY-MM`).
  case month(YearMonth)
  /// One day (`YYYY-MM-DD`), for intraday intervals.
  case day(MarketDay)
  /// Values sent as given, for forms not covered above, such as `2020-12-01T00:04:00` timestamps.
  case raw(String, String? = nil)

  /// The `RANGE` values to send.
  ///
  /// - Throws: `AlphaVantageError.invalid` for a non-positive trailing count, an end before the start, or a
  ///   blank raw value.
  func values() throws -> [String] {
    switch self {
    case .full:
      return ["full"]
    case .trailing(let count, let unit):
      guard count > 0 else { throw AlphaVantageError.invalid("RANGE count must be positive, got \(count)") }
      return ["\(count)\(unit.rawValue)"]
    case .dates(let start, let end):
      if let end {
        guard start <= end else { throw AlphaVantageError.invalid("RANGE end \(end) is before start \(start)") }
        return [start.rawValue, end.rawValue]
      }
      return [start.rawValue]
    case .month(let month):
      return [month.rawValue]
    case .day(let day):
      return [day.rawValue]
    case .raw(let start, let end):
      let values = [start] + (end.map { [$0] } ?? [])
      guard values.allSatisfy({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }) else {
        throw AlphaVantageError.invalid("RANGE values must not be blank")
      }
      return values
    }
  }
}

/// An analytics metric to calculate.
public enum AnalyticsCalculation: Hashable, Sendable {
  /// Correlation method.
  public enum CorrelationMethod: String, Hashable, Sendable, CaseIterable {
    case pearson = "PEARSON"
    case kendall = "KENDALL"
    case spearman = "SPEARMAN"
  }

  /// Smallest return.
  case min
  /// Largest return.
  case max
  /// Mean return.
  case mean
  /// Median return.
  case median
  /// Total return from start to end.
  case cumulativeReturn
  /// Population variance of returns, optionally annualized.
  case variance(annualized: Bool = false)
  /// Population standard deviation of returns, optionally annualized.
  case standardDeviation(annualized: Bool = false)
  /// Largest peak-to-trough drop.
  case maxDrawdown
  /// Returns placed in bins; Alpha Vantage defaults to 10 bins.
  case histogram(bins: Int? = nil)
  /// Autocorrelation at a lag; Alpha Vantage defaults to 1.
  case autocorrelation(lag: Int? = nil)
  /// Covariance matrix of the symbols, optionally annualized.
  case covariance(annualized: Bool = false)
  /// Correlation matrix of the symbols; Alpha Vantage defaults to Pearson.
  case correlation(method: CorrelationMethod? = nil)

  /// The metric's name without options, for example `STDDEV`.
  public var name: String {
    switch self {
    case .min: "MIN"
    case .max: "MAX"
    case .mean: "MEAN"
    case .median: "MEDIAN"
    case .cumulativeReturn: "CUMULATIVE_RETURN"
    case .variance: "VARIANCE"
    case .standardDeviation: "STDDEV"
    case .maxDrawdown: "MAX_DRAWDOWN"
    case .histogram: "HISTOGRAM"
    case .autocorrelation: "AUTOCORRELATION"
    case .covariance: "COVARIANCE"
    case .correlation: "CORRELATION"
    }
  }

  /// The value sent in `CALCULATIONS`, for example `STDDEV(annualized=True)` or `HISTOGRAM(bins=20)`.
  public var rawValue: String {
    switch self {
    case .variance(let annualized), .standardDeviation(let annualized), .covariance(let annualized):
      annualized ? "\(name)(annualized=True)" : name
    case .histogram(let bins):
      bins.map { "\(name)(bins=\($0))" } ?? name
    case .autocorrelation(let lag):
      lag.map { "\(name)(lag=\($0))" } ?? name
    case .correlation(let method):
      method.map { "\(name)(method=\($0.rawValue))" } ?? name
    case .min, .max, .mean, .median, .cumulativeReturn, .maxDrawdown:
      name
    }
  }

  /// `true` for the metrics `ANALYTICS_SLIDING_WINDOW` supports: mean, median, cumulative return, variance,
  /// standard deviation, covariance and correlation.
  public var supportsSlidingWindow: Bool {
    switch self {
    case .mean, .median, .cumulativeReturn, .variance, .standardDeviation, .covariance, .correlation: true
    case .min, .max, .maxDrawdown, .histogram, .autocorrelation: false
    }
  }

  /// Checks options.
  ///
  /// - Throws: `AlphaVantageError.invalid` for a non-positive `bins` or `lag`.
  func validate() throws {
    switch self {
    case .histogram(let bins?) where bins <= 0:
      throw AlphaVantageError.invalid("HISTOGRAM bins must be positive, got \(bins)")
    case .autocorrelation(let lag?) where lag <= 0:
      throw AlphaVantageError.invalid("AUTOCORRELATION lag must be positive, got \(lag)")
    default:
      break
    }
  }
}

enum AnalyticsParameters {
  /// Most symbols a premium key can send; free keys are limited to 5 by Alpha Vantage.
  static let maximumSymbols = 50

  /// Builds the query items shared by both analytics endpoints.
  ///
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, a blank or comma-containing
  ///   symbol, no calculations, or an invalid range or calculation option.
  static func queryItems(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval, ohlc: AnalyticsOHLC?,
                         calculations: [AnalyticsCalculation], function: Function) throws -> [URLQueryItem]
  {
    let trimmed = symbols.map { $0.trimmingCharacters(in: .whitespaces) }
    guard (1 ... maximumSymbols).contains(trimmed.count) else {
      throw AlphaVantageError.invalid("\(function.rawValue) takes 1 to \(maximumSymbols) symbols, got \(trimmed.count)")
    }
    if let bad = trimmed.first(where: { $0.isEmpty || $0.contains(",") }) {
      throw AlphaVantageError.invalid("Invalid symbol \"\(bad)\"")
    }
    guard !calculations.isEmpty else {
      throw AlphaVantageError.invalid("\(function.rawValue) needs at least one calculation")
    }
    try calculations.forEach { try $0.validate() }
    var items = [URLQueryItem(name: "SYMBOLS", value: trimmed.joined(separator: ","))]
    items += try range.values().map { URLQueryItem(name: "RANGE", value: $0) }
    items.append(URLQueryItem(name: "INTERVAL", value: interval.rawValue))
    if let ohlc {
      items.append(URLQueryItem(name: "OHLC", value: ohlc.rawValue))
    }
    items.append(URLQueryItem(name: "CALCULATIONS", value: calculations.map(\.rawValue).joined(separator: ",")))
    return items
  }
}
