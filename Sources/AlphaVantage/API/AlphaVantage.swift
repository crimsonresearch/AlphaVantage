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
///
/// To supply the key when each request is sent instead, use an ``APIKeyProvider`` or a closure:
/// `APIKeyModifier { try await keychain.alphaVantageKey() }`.
public final class AlphaVantage: HTTPTransferable, Sendable {
  public let session: URLSession

  /// Modifiers applied to every outgoing request, in order.
  public let requestModifiers: [any HTTPRequestModifier]

  /// Interceptors applied to every response. The first is always an ``AlphaVantageNoticeInterceptor``,
  /// which turns Alpha Vantage's error and rate-limit notices into ``AlphaVantageError``.
  public let interceptors: [any HTTPInterceptor]

  /// Retry policy for failed requests. `nil` disables retries.
  public var retryPolicy: RetryPolicy? { nil }

  /// Creates a client.
  ///
  /// - Parameters:
  ///   - session: The URL session used to send requests. Defaults to `.shared`.
  ///   - requestModifiers: Modifiers applied to every request, in order. Include an
  ///     ``APIKeyModifier``; without one, requests are sent without an API key and
  ///     Alpha Vantage rejects them.
  ///   - interceptors: Additional response interceptors, applied after the notice interceptor.
  public init(session: URLSession = .shared, requestModifiers: [any HTTPRequestModifier],
              interceptors: [any HTTPInterceptor] = [])
  {
    self.session = session
    self.requestModifiers = requestModifiers
    self.interceptors = [AlphaVantageNoticeInterceptor()] + interceptors
  }
}
