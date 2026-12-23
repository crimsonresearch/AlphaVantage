//
//  EconomicSeries.swift
//

import Foundation

/// A dated series of values, from the commodity and economic indicator endpoints, for example `WTI`, `CPI` or
/// `TREASURY_YIELD`.
public struct EconomicSeries: Codable, Hashable, Sendable {
  /// The series' name, for example `Crude Oil Prices WTI`.
  public let name: String
  /// Time between data points.
  public let interval: SeriesInterval
  /// Unit of the values, for example `dollars per barrel`, `percent` or `index 1982-1984=100`.
  public let unit: String
  /// The data points, in the order sent: latest first.
  public let data: [EconomicDataPoint]

  /// Creates a series.
  ///
  /// - Parameters:
  ///   - name: The series' name.
  ///   - interval: Time between data points.
  ///   - unit: Unit of the values.
  ///   - data: The data points.
  public init(name: String, interval: SeriesInterval, unit: String, data: [EconomicDataPoint]) {
    self.name = name
    self.interval = interval
    self.unit = unit
    self.data = data
  }
}

/// One value of an ``EconomicSeries``.
public struct EconomicDataPoint: Codable, Hashable, Sendable {
  /// First day of the period the value is for, for example `2026-11-01` for November 2026.
  public let date: MarketDay
  /// The value, in the series' ``EconomicSeries/unit``. `nil` when Alpha Vantage has none, which it sends as `.`.
  public let value: Decimal?

  /// Creates a data point.
  ///
  /// - Parameters:
  ///   - date: First day of the period.
  ///   - value: The value.
  public init(date: MarketDay, value: Decimal?) {
    self.date = date
    self.value = value
  }

  /// Decodes a data point; the value arrives as a string, `.` when missing.
  ///
  /// - Throws: `DecodingError` if the date or value is missing, or either is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.date = try container.decode(MarketDay.self, forKey: .date)
    let string = try container.decode(String.self, forKey: .value)
    if string == "." {
      self.value = nil
    } else if let value = NumberString.decimal(string) {
      self.value = value
    } else {
      throw DecodingError.dataCorruptedError(forKey: .value, in: container, debugDescription: "Not a number: \(string)")
    }
  }

  /// Encodes in Alpha Vantage's shape: the value as a string, `.` when missing.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(date, forKey: .date)
    try container.encode(value?.description ?? ".", forKey: .value)
  }

  private enum CodingKeys: String, CodingKey {
    case date
    case value
  }
}

/// Time between the data points of an ``EconomicSeries``, as Alpha Vantage reports it.
public enum SeriesInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case daily
  case weekly
  case monthly
  case quarterly
  case semiannual
  case annual
}

/// `daily`, `weekly` or `monthly`: the intervals of `WTI`, `BRENT`, `NATURAL_GAS`, `TREASURY_YIELD`,
/// `FEDERAL_FUNDS_RATE` and `GOLD_SILVER_HISTORY`.
public enum DailySeriesInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case daily
  case weekly
  case monthly
}

/// `monthly`, `quarterly` or `annual`: the intervals of the metal and agricultural commodities and `ALL_COMMODITIES`.
public enum MonthlySeriesInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case monthly
  case quarterly
  case annual
}
