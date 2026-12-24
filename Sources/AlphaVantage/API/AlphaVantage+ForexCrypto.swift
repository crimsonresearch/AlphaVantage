//
//  AlphaVantage+ForexCrypto.swift
//
//  Physical and digital currencies.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches the realtime exchange rate between two currencies, physical or digital.
  ///
  /// ```swift
  /// let rate = try await api.currencyExchangeRate(from: "BTC", to: "EUR")
  /// print(rate.rate) // EUR per BTC
  /// ```
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `USD` or `BTC`.
  ///   - to: Destination currency code, for example `JPY` or `EUR`.
  /// - Returns: The rate, with bid and ask when Alpha Vantage has them.
  /// - Throws: `AlphaVantageError` for an error notice, such as an unknown currency, or network, HTTP or decoding errors.
  func currencyExchangeRate(from: String, to: String) async throws -> CurrencyExchangeRate {
    try await object(for: CurrencyExchangeRateRequest(from: from, to: to))
  }

  /// Fetches open, high, low and close exchange rates of a currency pair: `FX_INTRADAY` (premium), `FX_DAILY`,
  /// `FX_WEEKLY` or `FX_MONTHLY`.
  ///
  /// ```swift
  /// let daily = try await api.forexTimeSeries(from: "EUR", to: "USD", period: .daily(outputSize: .full))
  /// ```
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `EUR`.
  ///   - to: Destination currency code, for example `USD`.
  ///   - period: Which series, with its options.
  /// - Returns: The series, latest bar first.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  func forexTimeSeries(from: String, to: String, period: ForexPeriod) async throws -> ForexTimeSeries {
    try await object(for: ForexTimeSeriesRequest(from: from, to: to, period: period))
  }

  /// Fetches prices and volume of a digital currency in a market currency: `CRYPTO_INTRADAY` (premium) or
  /// `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`.
  ///
  /// ```swift
  /// let weekly = try await api.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .weekly)
  /// ```
  ///
  /// - Parameters:
  ///   - symbol: Digital currency code, for example `BTC`.
  ///   - market: Market currency code, for example `EUR`.
  ///   - period: Which series, with its options.
  /// - Returns: The series, latest bar first.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  func cryptoTimeSeries(symbol: String, market: String, period: CryptoPeriod) async throws -> CryptoTimeSeries {
    try await object(for: CryptoTimeSeriesRequest(symbol: symbol, market: market, period: period))
  }
}
