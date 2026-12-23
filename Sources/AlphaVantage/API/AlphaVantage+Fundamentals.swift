//
//  AlphaVantage+Fundamentals.swift
//
//  Fundamental data: company profile, financial statements, earnings, listings and calendars.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches company information, financial ratios and key metrics for an equity.
  ///
  /// Alpha Vantage generally refreshes the data on the day a company reports earnings.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The company overview. Metrics Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors. An unknown symbol throws `DecodingError`.
  func companyOverview(symbol: String) async throws -> CompanyOverview {
    try await object(for: CompanyOverviewRequest(symbol: symbol))
  }

  /// Fetches the locations of a company's logo as PNG and SVG. The images themselves are not downloaded.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The logo's PNG and SVG URLs.
  /// - Throws: Network, HTTP or decoding errors.
  func companyLogo(symbol: String) async throws -> CompanyLogo {
    try await object(for: CompanyLogoRequest(symbol: symbol))
  }

  /// Fetches key metrics, sector allocation and holdings of an ETF.
  ///
  /// - Parameter symbol: ETF symbol, for example `QQQ`.
  /// - Returns: The ETF's profile. Metrics Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func etfProfile(symbol: String) async throws -> ETFProfile {
    try await object(for: ETFProfileRequest(symbol: symbol))
  }

  /// Fetches historical and declared future dividends of an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: Each dividend, latest first. Dates Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func dividends(symbol: String) async throws -> Dividends {
    try await object(for: DividendsRequest(symbol: symbol))
  }

  /// Fetches historical share splits of an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: Each split, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func splits(symbol: String) async throws -> Splits {
    try await object(for: SplitsRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly income statements of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func incomeStatement(symbol: String) async throws -> FinancialStatements<IncomeStatement> {
    try await object(for: IncomeStatementRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly balance sheets of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func balanceSheet(symbol: String) async throws -> FinancialStatements<BalanceSheet> {
    try await object(for: BalanceSheetRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly cash flow statements of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func cashFlow(symbol: String) async throws -> FinancialStatements<CashFlow> {
    try await object(for: CashFlowRequest(symbol: symbol))
  }

  /// Fetches quarterly basic and diluted shares outstanding of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `MSFT`.
  /// - Returns: One entry per fiscal quarter, latest first. Counts Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func sharesOutstanding(symbol: String) async throws -> SharesOutstanding {
    try await object(for: SharesOutstandingRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly earnings per share of a company, with estimates and surprise for quarters.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly earnings, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func earnings(symbol: String) async throws -> Earnings {
    try await object(for: EarningsRequest(symbol: symbol))
  }

  /// Fetches analysts' annual and quarterly EPS and revenue estimates for a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: One estimate per fiscal period, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  func earningsEstimates(symbol: String) async throws -> EarningsEstimates {
    try await object(for: EarningsEstimatesRequest(symbol: symbol))
  }

  /// Fetches active or delisted US stocks and ETFs, on the latest trading day or a day in history.
  ///
  /// - Parameters:
  ///   - date: Day to report listings for, from 2010-01-02. `nil` uses the latest trading day.
  ///   - state: `.active` or `.delisted` securities. `nil` uses Alpha Vantage's default, `.active`.
  /// - Returns: The securities, in the order sent (by symbol).
  /// - Throws: `AlphaVantageError.invalid` for a date before 2010-01-02, `AlphaVantageError.information` for a
  ///   notice such as a rate limit, or network, HTTP or decoding errors.
  func listingStatus(date: MarketDay? = nil, state: ListingState? = nil) async throws -> [ListedSecurity] {
    try await object(for: ListingStatusRequest(date: date, state: state))
  }

  /// Fetches companies expected to report earnings in the next 3, 6 or 12 months.
  ///
  /// - Parameters:
  ///   - symbol: Only this company, for example `IBM`. `nil` returns every company.
  ///   - horizon: How far ahead to look. `nil` uses Alpha Vantage's default, `.threeMonths`.
  /// - Returns: The upcoming reports, in the order sent (by report date).
  /// - Throws: `AlphaVantageError.information` for a notice such as a rate limit, or network, HTTP or decoding errors.
  func earningsCalendar(symbol: String? = nil, horizon: EarningsCalendarHorizon? = nil) async throws -> [UpcomingEarnings] {
    try await object(for: EarningsCalendarRequest(symbol: symbol, horizon: horizon))
  }

  /// Fetches initial public offerings expected in the next three months.
  ///
  /// - Returns: The upcoming IPOs, in the order sent (by date).
  /// - Throws: `AlphaVantageError.information` for a notice such as a rate limit, or network, HTTP or decoding errors.
  func ipoCalendar() async throws -> [UpcomingIPO] {
    try await object(for: IPOCalendarRequest())
  }
}
