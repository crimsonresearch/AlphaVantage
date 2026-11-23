//
//  AlphaVantage.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

/// Client for the Alpha Vantage API.
///
/// The client does not hold an API key. Create an ``APIKeyModifier`` and pass it in
/// `requestModifiers`; it adds the key to each request:
///
/// ```swift
/// let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "demo")])
/// ```
public final class AlphaVantage: HTTPTransferable, Sendable {
	public let session: URLSession

	/// Modifiers applied to every outgoing request, in order.
	public let requestModifiers: [any HTTPRequestModifier]

	/// Interceptors applied to every response. None by default.
	public var interceptors: [any HTTPInterceptor] { [] }

	/// Retry policy for failed requests. `nil` disables retries.
	public var retryPolicy: RetryPolicy? { nil }

	/// Creates a client.
	///
	/// - Parameters:
	///   - session: The URL session used to send requests. Defaults to `.shared`.
	///   - requestModifiers: Modifiers applied to every request, in order. Include an
	///     ``APIKeyModifier``; without one, requests are sent without an API key and
	///     Alpha Vantage rejects them.
	public init(session: URLSession = .shared, requestModifiers: [any HTTPRequestModifier]) {
		self.session = session
		self.requestModifiers = requestModifiers
	}

	public func getGlobalQuote(symbol: String) async throws -> GlobalQuote {
		try await object(for: GlobalQuoteRequest(symbol: symbol))
	}

	public func getTimeSeriesIntraday<T: Decodable>(symbol: String, interval: IntradayInterval) async throws -> T {
		try await object(for: TimeSeriesIntradayRequest<T>(symbol: symbol, interval: interval))
	}

	public func getTimeSeriesDaily(symbol: String) async throws -> TimeSeriesDaily {
		try await object(for: TimeSeriesDailyRequest(symbol: symbol))
	}

	public func getTimeSeriesWeekly(symbol: String) async throws -> TimeSeriesWeekly {
		try await object(for: TimeSeriesWeeklyRequest(symbol: symbol))
	}

	public func getTimeSeriesMonthly(symbol: String) async throws -> TimeSeriesMonthly {
		try await object(for: TimeSeriesMonthlyRequest(symbol: symbol))
	}

	public func getSymbolSearch(query: String) async throws -> [SearchSymbol] {
		try await object(for: SymbolSearchRequest(query: query))
	}

	public func getGlobalMarketStatus() async throws -> [GlobalMarketStatus.Market] {
		try await object(for: GlobalMarketStatusRequest()).markets
	}

	public func getTopGainersLosers() async throws -> TopGainersLosers {
		try await object(for: TopGainersLosersRequest())
	}
}
