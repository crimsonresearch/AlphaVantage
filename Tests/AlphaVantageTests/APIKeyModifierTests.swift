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
}
