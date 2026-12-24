//
//  APIKeyModifierTests.swift
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import Synchronization
import Testing

struct APIKeyModifierTests {
  private func apiKeys(_ url: URL?) -> [String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [] }
    return items.filter { $0.name == "apikey" }.compactMap(\.value)
  }

  @Test func addsKeyToHTTPRequest() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").httpRequest
    try await APIKeyModifier(apiKey: "secret").modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["secret"])
    let items = try URLComponents(url: #require(request.url), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
  }

  @Test func addsKeyToURLRequest() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").urlRequest
    try await APIKeyModifier(apiKey: "secret").modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["secret"])
  }

  @Test func replacesExistingKey() async throws {
    var request = try URLRequest(url: #require(URL(string: "https://www.alphavantage.co/query?apikey=old&function=GLOBAL_QUOTE")))
    try await APIKeyModifier(apiKey: "new").modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["new"])
  }

  @Test func emptyKeyFailsClosed() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").httpRequest
    await #expect(throws: URLError.self) {
      try await APIKeyModifier(apiKey: "").modify(&request, for: nil)
    }
  }

  @Test func keyIsNotSentToOtherHosts() async throws {
    let request = try HTTPRequest(method: .get, url: #require(URL(string: "https://example.com/query")))
    let modified = try await request.modify([APIKeyModifier(apiKey: "secret")], for: nil)
    #expect(apiKeys(modified.url).isEmpty)
  }

  @Test func clientSendsKeyThroughModifier() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GlobalQuote", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)

    #expect(api.requestModifiers.first is APIKeyModifier)
    _ = try await api.globalQuote(symbol: "IBM")
    #expect(apiKeys(captured.withLock { $0 }) == ["demo"])
  }

  // MARK: - Providers

  /// Counts calls and returns the current key, which a test can change between requests.
  private final class RotatingKey: APIKeyProvider {
    let key: Mutex<String>
    let calls = Mutex(0)

    init(_ key: String) {
      self.key = Mutex(key)
    }

    func apiKey() async throws -> String {
      calls.withLock { $0 += 1 }
      return key.withLock { $0 }
    }
  }

  private struct Unavailable: Error {}

  @Test func providerSuppliesKeyForEachRequest() async throws {
    let provider = RotatingKey("first")
    let modifier = APIKeyModifier(provider: provider)
    var request = try GlobalQuoteRequest(symbol: "IBM").httpRequest
    try await modifier.modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["first"])

    provider.key.withLock { $0 = "rotated" }
    try await modifier.modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["rotated"])
    #expect(provider.calls.withLock { $0 } == 2)
  }

  @Test func closureSuppliesKey() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").urlRequest
    try await APIKeyModifier { "from-closure" }.modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["from-closure"])
  }

  @Test func providerErrorFailsRequestUnchanged() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").httpRequest
    let original = request.url
    await #expect(throws: Unavailable.self) {
      try await APIKeyModifier { throw Unavailable() }.modify(&request, for: nil)
    }
    #expect(request.url == original)
  }

  @Test func emptyProvidedKeyFailsClosed() async throws {
    var request = try GlobalQuoteRequest(symbol: "IBM").urlRequest
    await #expect(throws: URLError.self) {
      try await APIKeyModifier { "" }.modify(&request, for: nil)
    }
    #expect(apiKeys(request.url).isEmpty)
  }

  @Test func clientUsesProvider() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GlobalQuote", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [MockURLProtocol.self]
    let api = AlphaVantage(session: URLSession(configuration: configuration), requestModifiers: [
      APIKeyModifier { "provided" },
      HTTPRequestHeadersModifier(headerFields: [.xTestIdentifier: identifier]),
    ])
    _ = try await api.globalQuote(symbol: "IBM")
    #expect(apiKeys(captured.withLock { $0 }) == ["provided"])
  }

  // MARK: - Hosts

  @Test(arguments: ["https://example.com/query", "https://alphavantage.co.evil.com/query", "https://www.alphavantage.co.evil.com/query"])
  func directCallDoesNotSendKeyToOtherHosts(url: String) async throws {
    let provider = RotatingKey("secret")
    var request = try URLRequest(url: #require(URL(string: url)))
    try await APIKeyModifier(provider: provider).modify(&request, for: nil)
    var httpRequest = try HTTPRequest(method: .get, url: #require(URL(string: url)))
    try await APIKeyModifier(provider: provider).modify(&httpRequest, for: nil)
    #expect(apiKeys(request.url).isEmpty)
    #expect(apiKeys(httpRequest.url).isEmpty)
    #expect(provider.calls.withLock { $0 } == 0)
  }

  @Test func hostMatchIgnoresCase() async throws {
    var request = try URLRequest(url: #require(URL(string: "https://WWW.AlphaVantage.co/query?function=GLOBAL_QUOTE")))
    try await APIKeyModifier(apiKey: "secret").modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["secret"])
  }

  @Test func customHostReceivesKey() async throws {
    var request = try URLRequest(url: #require(URL(string: "https://proxy.example.com/query")))
    try await APIKeyModifier(apiKey: "secret", allowedHosts: ["proxy.example.com"]).modify(&request, for: nil)
    #expect(apiKeys(request.url) == ["secret"])
  }

  // MARK: - Redaction

  @Test func descriptionsAndReflectionHideKey() {
    let modifier = APIKeyModifier(apiKey: "super-secret-key")
    var dumped = ""
    dump(modifier, to: &dumped)
    for text in [modifier.description, modifier.debugDescription, String(describing: modifier), String(reflecting: modifier), dumped] {
      #expect(!text.contains("super-secret-key"))
    }
    #expect(modifier.description.contains("www.alphavantage.co"))
  }
}
