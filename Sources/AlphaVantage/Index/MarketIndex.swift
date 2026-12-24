//
//  MarketIndex.swift
//

import Foundation

/// A market index symbol for `INDEX_DATA`, such as `DJI` or `SPX`.
///
/// The constants cover the indices Alpha Vantage documents individually. Others listed by
/// `INDEX_CATALOG` can be created from their symbol: `MarketIndex("DJS")` or `"DJS"`.
public struct MarketIndex: RawRepresentable, Hashable, Codable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {
  /// The index symbol.
  public let rawValue: String

  /// Creates an index from its symbol.
  ///
  /// - Parameter rawValue: The index symbol, for example `DJI`.
  public init(rawValue: String) {
    self.rawValue = rawValue
  }

  /// Creates an index from its symbol.
  ///
  /// - Parameter symbol: The index symbol, for example `DJI`.
  public init(_ symbol: String) {
    self.init(rawValue: symbol)
  }

  public init(stringLiteral value: String) {
    self.init(rawValue: value)
  }

  public var description: String {
    rawValue
  }

  /// Dow Jones Industrial Average.
  public static let dji: MarketIndex = "DJI"
  /// S&P 500.
  public static let spx: MarketIndex = "SPX"
  /// Nasdaq Composite.
  public static let comp: MarketIndex = "COMP"
  /// Nasdaq-100.
  public static let ndx: MarketIndex = "NDX"
  /// CBOE Volatility Index.
  public static let vix: MarketIndex = "VIX"
  /// Russell 2000.
  public static let rut: MarketIndex = "RUT"
}

/// Time between two consecutive `INDEX_DATA` data points.
public enum IndexInterval: String, Hashable, CaseIterable, Sendable, Codable, CustomStringConvertible {
  case daily
  case weekly
  case monthly

  public var description: String {
    rawValue
  }
}
