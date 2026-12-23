//
//  AlphaVantage+EconomicIndicators.swift
//
//  US economic indicators.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches US real gross domestic product, in billions of dollars.
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.annual`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func realGDP(interval: RealGDPInterval? = nil) async throws -> EconomicSeries {
    try await object(for: RealGDPRequest(interval: interval))
  }

  /// Fetches the US Treasury yield for one maturity, in percent.
  ///
  /// - Parameters:
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  ///   - maturity: The maturity. `nil` uses Alpha Vantage's default, `.tenYears`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func treasuryYield(interval: DailySeriesInterval? = nil, maturity: TreasuryMaturity? = nil) async throws -> EconomicSeries {
    try await object(for: TreasuryYieldRequest(interval: interval, maturity: maturity))
  }

  /// Fetches the effective federal funds rate, in percent.
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func federalFundsRate(interval: DailySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: FederalFundsRateRequest(interval: interval))
  }

  /// Fetches the US consumer price index for all urban consumers (1982–1984 = 100).
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func cpi(interval: CPIInterval? = nil) async throws -> EconomicSeries {
    try await object(for: CPIRequest(interval: interval))
  }

  /// Fetches a US economic indicator that takes no parameters: real GDP per capita, inflation, retail sales, durable
  /// goods orders, unemployment or nonfarm payroll.
  ///
  /// - Parameter indicator: The indicator.
  /// - Returns: The series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func economicIndicator(_ indicator: EconomicIndicator) async throws -> EconomicSeries {
    try await object(for: EconomicIndicatorRequest(indicator: indicator))
  }
}
