//
//  AlphaVantage+Intelligence.swift
//
//  Alpha Intelligence: news, transcripts, movers, insider, institutional and congressional activity, analytics.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches live and historical market news with sentiment. Premium.
  ///
  /// - Parameters:
  ///   - tickers: Only articles mentioning all of these, for example `["COIN", "CRYPTO:BTC", "FOREX:USD"]`.
  ///   - topics: Only articles covering all of these topics.
  ///   - timeFrom: Only articles published at or after this time (UTC, to the minute).
  ///   - timeTo: Only articles published at or before this time.
  ///   - sort: Result order; Alpha Vantage defaults to latest first.
  ///   - limit: Most articles, `1` to `1000`; Alpha Vantage defaults to `50`.
  /// - Returns: The matching articles.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, or network, HTTP or decoding errors.
  func newsSentiment(tickers: [String]? = nil, topics: [NewsTopics]? = nil, timeFrom: Date? = nil,
                     timeTo: Date? = nil, sort: NewsSort? = nil, limit: Int? = nil) async throws -> NewsSentiment
  {
    try await object(for: NewsSentimentRequest(tickers: tickers, topics: topics, timeFrom: timeFrom, timeTo: timeTo,
                                               sort: sort, limit: limit))
  }

  /// Fetches a company's earnings call transcript for one fiscal quarter, with turn-by-turn sentiment.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - quarter: Fiscal quarter, from 2010Q1.
  /// - Returns: The transcript, turns in order.
  /// - Throws: `AlphaVantageError.invalid` for a quarter before 2010Q1, or network, HTTP or decoding errors.
  func earningsCallTranscript(symbol: String, quarter: FiscalQuarter) async throws -> EarningsCallTranscript {
    try await object(for: EarningsCallTranscriptRequest(symbol: symbol, quarter: quarter))
  }

  /// Fetches the top 20 gainers, losers and most actively traded tickers in the US market.
  ///
  /// - Parameter entitlement: `.realtime` or `.delayed` data during the US trading day (premium). Left `nil`,
  ///   end-of-day data.
  /// - Returns: The three lists.
  /// - Throws: Network, HTTP or decoding errors.
  func topGainersLosers(entitlement: Entitlement? = nil) async throws -> TopGainersLosers {
    try await object(for: TopGainersLosersRequest(entitlement: entitlement))
  }

  /// Fetches latest and historical insider transactions for a company.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - from: Only transactions on or after this day. `nil` returns all.
  /// - Returns: The transactions, newest first.
  /// - Throws: Network, HTTP or decoding errors.
  func insiderTransactions(symbol: String, from: MarketDay? = nil) async throws -> [InsiderTransaction] {
    try await object(for: InsiderTransactionsRequest(symbol: symbol, from: from))
  }

  /// Fetches institutional ownership and holdings for an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The ownership summary and every institutional holder, most shares first.
  /// - Throws: Network, HTTP or decoding errors.
  func institutionalHoldings(symbol: String) async throws -> InstitutionalHoldings {
    try await object(for: InstitutionalHoldingsRequest(symbol: symbol))
  }

  /// Fetches stock trades disclosed by US congressional representatives, for a stock, a politician, or both.
  ///
  /// - Parameters:
  ///   - symbol: Stock symbol, for example `AAPL`.
  ///   - bioguideID: Politician's Bioguide ID, for example `S000510`.
  /// - Returns: The trades, newest transaction first.
  /// - Throws: `AlphaVantageError.invalid` unless at least one of `symbol` and `bioguideID` is given, or network,
  ///   HTTP or decoding errors.
  func congressTrades(symbol: String? = nil, bioguideID: String? = nil) async throws -> CongressTrades {
    try await object(for: CongressTradesRequest(symbol: symbol, bioguideID: bioguideID))
  }

  /// Fetches every member of the US Congress Alpha Vantage tracks, with their terms. Use a bioguide ID from here
  /// with ``congressTrades(symbol:bioguideID:)``.
  ///
  /// - Returns: The politicians, in the order sent.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  func politicianMetadata() async throws -> [Politician] {
    try await object(for: PoliticianMetadataRequest())
  }

  /// Calculates return analytics (mean, variance, correlation and more) for symbols over one window.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5).
  ///   - range: The data range.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use; Alpha Vantage defaults to close.
  ///   - calculations: Metrics to calculate.
  /// - Returns: The metadata and each calculation's result.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, `AlphaVantageError.errorMessage` if Alpha
  ///   Vantage rejects the request, or network, HTTP or decoding errors.
  func analyticsFixedWindow(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval,
                            ohlc: AnalyticsOHLC? = nil, calculations: [AnalyticsCalculation]) async throws -> AnalyticsFixedWindow
  {
    try await object(for: AnalyticsFixedWindowRequest(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                      calculations: calculations))
  }

  /// Calculates running return analytics (moving mean, variance, correlation and more) over sliding windows.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5).
  ///   - range: The data range.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use; Alpha Vantage defaults to close.
  ///   - windowSize: Data points per window, at least 10.
  ///   - calculations: Metrics to calculate; free keys may request one per call.
  /// - Returns: The metadata and each calculation's running series.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, `AlphaVantageError.errorMessage` if Alpha
  ///   Vantage rejects the request, or network, HTTP or decoding errors.
  func analyticsSlidingWindow(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval,
                              ohlc: AnalyticsOHLC? = nil, windowSize: Int,
                              calculations: [AnalyticsCalculation]) async throws -> AnalyticsSlidingWindow
  {
    try await object(for: AnalyticsSlidingWindowRequest(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                        windowSize: windowSize, calculations: calculations))
  }
}
