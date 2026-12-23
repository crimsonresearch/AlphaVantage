//
//  APIKeyModifier.swift
//
//  Adds the Alpha Vantage `apikey` query parameter to outgoing requests.
//

#if canImport(FoundationNetworking)
import FoundationNetworking
#else
import Foundation
#endif
import HTTPRequestable
import HTTPTypes
import HTTPTypesFoundation

/// A request modifier that adds the Alpha Vantage API key as the `apikey` query parameter.
///
/// The key is only added to requests for the hosts in ``allowedHosts`` (by default `www.alphavantage.co`), so it is
/// never sent to another server. Any existing `apikey` query item is replaced. The key is never included in the
/// modifier's description, debug description or reflection, so logging the modifier doesn't reveal it.
///
/// Give it a fixed key, or an ``APIKeyProvider`` (or closure) that supplies the key for each request:
///
/// ```swift
/// let fixed = APIKeyModifier(apiKey: "demo")
/// let dynamic = APIKeyModifier { try await keychain.alphaVantageKey() }
/// ```
public struct APIKeyModifier: HTTPRequestModifier {
  /// Name of the query parameter Alpha Vantage reads the key from.
  public static let queryItemName = "apikey"

  /// Default host the key is sent to.
  public static let defaultHost = "www.alphavantage.co"

  /// Hosts the key may be sent to. HTTPRequestable skips the modifier for any other host, and the modifier checks
  /// again itself, so calling `modify(_:for:)` directly can't send the key elsewhere either.
  public let allowedHosts: Set<String>?

  private let provider: any APIKeyProvider

  /// Creates a modifier for a fixed key.
  ///
  /// - Parameters:
  ///   - apiKey: Your Alpha Vantage API key.
  ///   - allowedHosts: Hosts the key may be sent to. Defaults to `www.alphavantage.co`.
  public init(apiKey: String, allowedHosts: Set<String> = [APIKeyModifier.defaultHost]) {
    self.init(provider: FixedAPIKeyProvider(key: apiKey), allowedHosts: allowedHosts)
  }

  /// Creates a modifier that asks `provider` for the key for each request.
  ///
  /// - Parameters:
  ///   - provider: Supplies the key when a request is sent.
  ///   - allowedHosts: Hosts the key may be sent to. Defaults to `www.alphavantage.co`.
  public init(provider: any APIKeyProvider, allowedHosts: Set<String> = [APIKeyModifier.defaultHost]) {
    self.provider = provider
    self.allowedHosts = allowedHosts
  }

  /// Creates a modifier that calls `apiKey` for the key for each request.
  ///
  /// - Parameters:
  ///   - allowedHosts: Hosts the key may be sent to. Defaults to `www.alphavantage.co`.
  ///   - apiKey: Returns the key when a request is sent. If it throws, the request fails with that error.
  public init(allowedHosts: Set<String> = [APIKeyModifier.defaultHost],
              apiKey: @escaping @Sendable () async throws -> String)
  {
    self.init(provider: ClosureAPIKeyProvider(closure: apiKey), allowedHosts: allowedHosts)
  }

  /// Adds the `apikey` query item to an `HTTPRequest` for an allowed host; leaves other requests unchanged.
  ///
  /// - Parameters:
  ///   - request: The request to modify.
  ///   - session: The session sending the request. Unused.
  /// - Throws: The provider's error, `URLError(.userAuthenticationRequired)` if the key is empty, or
  ///   `URLError(.badURL)` if the request has no valid URL.
  public func modify(_ request: inout HTTPRequest, for _: URLSession?) async throws {
    guard isAllowed(url: request.url) else {
      return
    }
    request.url = try await authorizedURL(request.url)
  }

  /// Adds the `apikey` query item to a `URLRequest` for an allowed host; leaves other requests unchanged.
  ///
  /// - Parameters:
  ///   - request: The request to modify.
  ///   - session: The session sending the request. Unused.
  /// - Throws: The provider's error, `URLError(.userAuthenticationRequired)` if the key is empty, or
  ///   `URLError(.badURL)` if the request has no valid URL.
  public func modify(_ request: inout URLRequest, for _: URLSession?) async throws {
    guard isAllowed(url: request.url) else {
      return
    }
    request.url = try await authorizedURL(request.url)
  }

  /// Returns `url` with the `apikey` query item set, replacing any existing one.
  func authorizedURL(_ url: URL?) async throws -> URL {
    guard let url, var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
      throw URLError(.badURL)
    }
    let apiKey = try await provider.apiKey()
    // Fail closed: never send a request without a key.
    guard !apiKey.isEmpty else {
      throw URLError(.userAuthenticationRequired)
    }
    var items = (components.queryItems ?? []).filter { $0.name != Self.queryItemName }
    items.append(URLQueryItem(name: Self.queryItemName, value: apiKey))
    components.queryItems = items
    guard let authorized = components.url else {
      throw URLError(.badURL)
    }
    return authorized
  }
}

extension APIKeyModifier: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
  public var description: String {
    "APIKeyModifier(apiKey: <redacted>, allowedHosts: \(allowedHosts.map { $0.sorted().description } ?? "any"))"
  }

  public var debugDescription: String {
    description
  }

  /// Reflects only ``allowedHosts``, so `dump` and debuggers don't show the key.
  public var customMirror: Mirror {
    Mirror(self, children: ["allowedHosts": allowedHosts as Any], displayStyle: .struct)
  }
}
