//
//  AlphaVantage+CoreStocks.swift
//
//  Core stock APIs: quotes, time series, search and market status.
//

import Foundation
import HTTPRequestable

public extension AlphaVantage {
  /// Fetches the latest price and volume for one ticker.
  ///
  /// - Parameters:
  ///   - symbol: Global ticker, for example `IBM` or `300135.SHZ`.
  ///   - entitlement: `.realtime` or `.delayed` US market data (premium). Left `nil`, end-of-day data.
  /// - Returns: The decoded quote.
  /// - Throws: Network, HTTP or decoding errors.
  func globalQuote(symbol: String, entitlement: Entitlement? = nil) async throws -> GlobalQuote {
    try await object(for: GlobalQuoteRequest(symbol: symbol, entitlement: entitlement))
  }

  /// Fetches intraday OHLCV bars. Optional parameters left `nil` are not sent; see
  /// ``TimeSeriesIntradayRequest/init(symbol:interval:adjusted:extendedHours:month:outputSize:entitlement:)``.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM`.
  ///   - interval: Time between two consecutive data points.
  ///   - adjusted: `false` returns raw (as-traded) values.
  ///   - extendedHours: `false` returns regular trading hours only.
  ///   - month: A month in history to query, since 2000-01.
  ///   - outputSize: `.compact` (latest 100 points) or `.full`.
  ///   - entitlement: `.realtime` or `.delayed` data (premium).
  /// - Returns: The bars, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  func timeSeriesIntraday(symbol: String, interval: IntradayInterval, adjusted: Bool? = nil,
                          extendedHours: Bool? = nil, month: YearMonth? = nil,
                          outputSize: OutputSize? = nil, entitlement: Entitlement? = nil) async throws -> StockTimeSeries
  {
    try await object(for: TimeSeriesIntradayRequest(symbol: symbol, interval: interval, adjusted: adjusted,
                                                    extendedHours: extendedHours, month: month,
                                                    outputSize: outputSize, entitlement: entitlement))
  }

  /// Fetches raw (as-traded) daily OHLCV bars.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  ///   - outputSize: `.compact` (latest 100 points, the default) or `.full` (25+ years, premium).
  ///     Left `nil`, it is not sent.
  /// - Returns: The decoded daily time series.
  /// - Throws: Network, HTTP or decoding errors.
  func timeSeriesDaily(symbol: String, outputSize: OutputSize? = nil) async throws -> StockTimeSeries {
    try await object(for: TimeSeriesDailyRequest(symbol: symbol, outputSize: outputSize))
  }

  /// Fetches daily OHLCV with adjusted close and split/dividend events. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  ///   - outputSize: `.compact` (latest 100 points, the default) or `.full` (25+ years). Left `nil`, it is not sent.
  ///   - entitlement: `.realtime` or `.delayed` data during the US trading day. Left `nil`, historical data.
  /// - Returns: The decoded daily adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  func timeSeriesDailyAdjusted(symbol: String, outputSize: OutputSize? = nil,
                               entitlement: Entitlement? = nil) async throws -> AdjustedStockTimeSeries
  {
    try await object(for: TimeSeriesDailyAdjustedRequest(symbol: symbol, outputSize: outputSize, entitlement: entitlement))
  }

  func timeSeriesWeekly(symbol: String) async throws -> StockTimeSeries {
    try await object(for: TimeSeriesWeeklyRequest(symbol: symbol))
  }

  /// Fetches weekly OHLCV with adjusted close and weekly dividends, covering 25+ years.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Returns: The decoded weekly adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  func timeSeriesWeeklyAdjusted(symbol: String) async throws -> AdjustedStockTimeSeries {
    try await object(for: TimeSeriesWeeklyAdjustedRequest(symbol: symbol))
  }

  func timeSeriesMonthly(symbol: String) async throws -> StockTimeSeries {
    try await object(for: TimeSeriesMonthlyRequest(symbol: symbol))
  }

  /// Fetches monthly OHLCV with adjusted close and monthly dividends, covering 25+ years.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Returns: The decoded monthly adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  func timeSeriesMonthlyAdjusted(symbol: String) async throws -> AdjustedStockTimeSeries {
    try await object(for: TimeSeriesMonthlyAdjustedRequest(symbol: symbol))
  }

  /// Fetches realtime quotes for up to 100 US-traded symbols, including extended hours. Premium.
  ///
  /// - Parameter symbols: 1 to 100 symbols, for example `["MSFT", "AAPL", "IBM"]`.
  /// - Returns: One quote per symbol Alpha Vantage returned.
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, or network, HTTP or
  ///   decoding errors.
  func realtimeBulkQuotes(symbols: [String]) async throws -> [RealtimeBulkQuote] {
    try await object(for: RealtimeBulkQuotesRequest(symbols: symbols))
  }

  /// Fetches top-of-book bid and ask for up to 100 US-traded symbols, including extended hours. Premium.
  ///
  /// - Parameter symbols: 1 to 100 symbols, for example `["MSFT", "AAPL", "IBM"]`.
  /// - Returns: One bid/ask quote per symbol Alpha Vantage returned.
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, or network, HTTP or
  ///   decoding errors.
  func realtimeBulkBidAsk(symbols: [String]) async throws -> [RealtimeBidAsk] {
    try await object(for: RealtimeBulkBidAskRequest(symbols: symbols))
  }

  func symbolSearch(query: String) async throws -> [SearchSymbol] {
    try await object(for: SymbolSearchRequest(query: query))
  }

  func globalMarketStatus() async throws -> [GlobalMarketStatus.Market] {
    try await object(for: GlobalMarketStatusRequest()).markets
  }
}
