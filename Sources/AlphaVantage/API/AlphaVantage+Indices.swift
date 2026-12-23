//
//  AlphaVantage+Indices.swift
//
//  Market indices.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches every index symbol ``indexData(symbol:interval:)`` supports, with its long-form name.
  ///
  /// - Returns: Index symbol to name. Names are exactly as Alpha Vantage sends them; no order is implied.
  /// - Throws: Network, HTTP or decoding errors.
  func indexCatalog() async throws -> [MarketIndex: String] {
    try await object(for: IndexCatalogRequest())
  }

  /// Fetches daily, weekly or monthly OHLC history for a market index. Premium.
  ///
  /// - Parameters:
  ///   - symbol: The index, for example `.dji` or `.spx`.
  ///   - interval: Time between data points.
  /// - Returns: The index time series, most recent first.
  /// - Throws: Network, HTTP or decoding errors.
  func indexData(symbol: MarketIndex, interval: IndexInterval) async throws -> IndexTimeSeries {
    try await object(for: IndexDataRequest(symbol: symbol, interval: interval))
  }
}
