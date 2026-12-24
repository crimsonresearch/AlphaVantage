//
//  AlphaVantage+Options.swift
//
//  Options data: chains, put/call and volume/open interest ratios.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches the realtime US options chain for a symbol, sorted by expiration and then strike. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - requireGreeks: `true` adds implied volatility and greeks.
  ///   - contract: One OCC contract ID instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day (today or later).
  /// - Returns: The matching contracts.
  /// - Throws: `AlphaVantageError.invalid` for an empty `contract`, or network, HTTP or decoding errors.
  func realtimeOptions(symbol: String, requireGreeks: Bool? = nil, contract: String? = nil,
                       expiration: MarketDay? = nil) async throws -> [OptionContract]
  {
    try await object(for: RealtimeOptionsRequest(symbol: symbol, requireGreeks: requireGreeks, contract: contract,
                                                 expiration: expiration))
  }

  /// Fetches the full options chain for a symbol on one trading day, with implied volatility and greeks. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  ///   - contract: One OCC contract ID instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day.
  /// - Returns: The contracts, sorted by expiration and then strike.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01 or an empty `contract`, or network,
  ///   HTTP or decoding errors.
  func historicalOptions(symbol: String, date: MarketDay? = nil, contract: String? = nil,
                         expiration: MarketDay? = nil) async throws -> [OptionContract]
  {
    try await object(for: HistoricalOptionsRequest(symbol: symbol, date: date, contract: contract, expiration: expiration))
  }

  /// Fetches realtime put-call ratios for a symbol's whole option chain and per expiration date.
  ///
  /// - Parameter symbol: Underlying equity, for example `IBM`.
  /// - Returns: The full-chain ratio and the ratio per expiration, earliest first.
  /// - Throws: Network, HTTP or decoding errors.
  func realtimePutCallRatio(symbol: String) async throws -> PutCallRatio {
    try await object(for: RealtimePutCallRatioRequest(symbol: symbol))
  }

  /// Fetches put-call ratios for a symbol's whole option chain and per expiration date, on one trading day.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  /// - Returns: The ratios, with `date` set to the trading day they are for.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01, or network, HTTP or decoding errors.
  func historicalPutCallRatio(symbol: String, date: MarketDay? = nil) async throws -> PutCallRatio {
    try await object(for: HistoricalPutCallRatioRequest(symbol: symbol, date: date))
  }

  /// Fetches the realtime volume-to-open-interest ratio for every contract in a symbol's option chain.
  ///
  /// - Parameter symbol: Underlying equity, for example `NVDA`.
  /// - Returns: One ratio per contract, sorted by expiration and then strike. A ratio is `nil` when none is reported.
  /// - Throws: Network, HTTP or decoding errors.
  func realtimeVolumeOpenInterestRatio(symbol: String) async throws -> VolumeOpenInterestRatio {
    try await object(for: RealtimeVolumeOpenInterestRatioRequest(symbol: symbol))
  }

  /// Fetches the volume-to-open-interest ratio for every contract in a symbol's option chain, on one trading day.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `NVDA`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  /// - Returns: One ratio per contract, with `date` set. A ratio is `nil` when none is reported.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01, or network, HTTP or decoding errors.
  func historicalVolumeOpenInterestRatio(symbol: String, date: MarketDay? = nil) async throws -> VolumeOpenInterestRatio {
    try await object(for: HistoricalVolumeOpenInterestRatioRequest(symbol: symbol, date: date))
  }
}
