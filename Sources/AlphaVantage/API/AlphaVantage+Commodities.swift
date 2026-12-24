//
//  AlphaVantage+Commodities.swift
//
//  Commodity prices.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches crude oil (WTI or Brent) or natural gas prices.
  ///
  /// - Parameters:
  ///   - energy: The commodity.
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The price series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func energyPrices(_ energy: Energy, interval: DailySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: EnergyPriceRequest(energy: energy, interval: interval))
  }

  /// Fetches global prices of a metal or agricultural commodity, or the global index of all commodities.
  ///
  /// - Parameters:
  ///   - commodity: The commodity.
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The price series, latest first. Values Alpha Vantage doesn't have, common before 1992, are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func commodityPrices(_ commodity: Commodity, interval: MonthlySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: CommodityPriceRequest(commodity: commodity, interval: interval))
  }

  /// Fetches the live spot price of gold or silver.
  ///
  /// - Parameter metal: Gold or silver.
  /// - Returns: The spot price and when it was taken.
  /// - Throws: Network, HTTP or decoding errors.
  func goldSilverSpot(_ metal: PreciousMetal) async throws -> PreciousMetalSpotPrice {
    try await object(for: GoldSilverSpotRequest(metal: metal))
  }

  /// Fetches daily, weekly or monthly gold or silver prices.
  ///
  /// - Parameters:
  ///   - metal: Gold or silver.
  ///   - interval: Time between prices.
  /// - Returns: The prices, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func goldSilverHistory(_ metal: PreciousMetal, interval: DailySeriesInterval) async throws -> PreciousMetalHistory {
    try await object(for: GoldSilverHistoryRequest(metal: metal, interval: interval))
  }
}
