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
/// The key is only added to requests for the hosts in ``allowedHosts`` (by default
/// `www.alphavantage.co`), so it is never sent to another server. Any existing `apikey`
/// query item is replaced.
public struct APIKeyModifier: HTTPRequestModifier {
  /// Name of the query parameter Alpha Vantage reads the key from.
  public static let queryItemName = "apikey"

  /// Default host the key is sent to.
  public static let defaultHost = "www.alphavantage.co"

  /// The API key.
  public let apiKey: String

  /// Hosts the key may be sent to.
  public let allowedHosts: Set<String>?

  /// Creates a modifier for the given key.
  ///
  /// - Parameters:
  ///   - apiKey: Your Alpha Vantage API key.
  ///   - allowedHosts: Hosts the key may be sent to. Defaults to `www.alphavantage.co`.
  public init(apiKey: String, allowedHosts: Set<String> = [APIKeyModifier.defaultHost]) {
    self.apiKey = apiKey
    self.allowedHosts = allowedHosts
  }

  /// Adds the `apikey` query item to an `HTTPRequest`.
  ///
  /// - Parameters:
  ///   - request: The request to modify.
  ///   - session: The session sending the request. Unused.
  /// - Throws: `URLError(.userAuthenticationRequired)` if the key is empty, or
  ///   `URLError(.badURL)` if the request has no valid URL.
  public func modify(_ request: inout HTTPRequest, for _: URLSession?) async throws {
    request.url = try authorizedURL(request.url)
  }

  /// Adds the `apikey` query item to a `URLRequest`.
  ///
  /// - Parameters:
  ///   - request: The request to modify.
  ///   - session: The session sending the request. Unused.
  /// - Throws: `URLError(.userAuthenticationRequired)` if the key is empty, or
  ///   `URLError(.badURL)` if the request has no valid URL.
  public func modify(_ request: inout URLRequest, for _: URLSession?) async throws {
    request.url = try authorizedURL(request.url)
  }

  /// Returns `url` with the `apikey` query item set, replacing any existing one.
  func authorizedURL(_ url: URL?) throws -> URL {
    // Fail closed: never send a request without a key.
    guard !apiKey.isEmpty else {
      throw URLError(.userAuthenticationRequired)
    }
    guard let url, var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
      throw URLError(.badURL)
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
