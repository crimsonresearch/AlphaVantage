//
//  APIKeyProvider.swift
//
//  Supplies the Alpha Vantage API key when a request is sent, rather than when the client is created.
//

import Foundation

/// Supplies the Alpha Vantage API key for each request.
///
/// Use a provider with ``APIKeyModifier/init(provider:allowedHosts:)`` when the key isn't known when the client is
/// created, can change while it runs (rotation, a key per signed-in user), or should not stay in memory between
/// requests, for example when it lives in the Keychain:
///
/// ```swift
/// struct KeychainAPIKey: APIKeyProvider {
///   func apiKey() async throws -> String {
///     try await Keychain.shared.string(for: "alphavantage")
///   }
/// }
///
/// let api = AlphaVantage(requestModifiers: [APIKeyModifier(provider: KeychainAPIKey())])
/// ```
///
/// ``APIKeyModifier`` asks for the key once per request, and only for requests to its allowed hosts.
public protocol APIKeyProvider: Sendable {
  /// Returns the API key to send.
  ///
  /// - Returns: The key. An empty key fails the request with `URLError(.userAuthenticationRequired)`.
  /// - Throws: Any error; the request fails with it and is not sent.
  func apiKey() async throws -> String
}

/// A provider backed by a closure.
struct ClosureAPIKeyProvider: APIKeyProvider {
  let closure: @Sendable () async throws -> String

  func apiKey() async throws -> String {
    try await closure()
  }
}

/// A provider that always returns the same key.
struct FixedAPIKeyProvider: APIKeyProvider {
  let key: String

  func apiKey() async throws -> String {
    key
  }
}
