//
//  TestSupport.swift
//
//  Helpers for serving fixtures through HTTPRequestable's `MockURLProtocol`.
//

import AlphaVantage
import Foundation
import HTTPRequestable
import HTTPTypes
import MockURLProtocol

extension AlphaVantage {
  /// A client whose requests are served by `MockURLProtocol`.
  ///
  /// Every request carries `X-Test-Identifier: <testIdentifier>`, so a handler registered with
  /// `MockURLProtocol.setRequestHandler(_:forIdentifier:)` answers it. Handlers are used once.
  static func mocked(testIdentifier: String) -> AlphaVantage {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [MockURLProtocol.self]
    let identifierModifier = HTTPRequestHeadersModifier(headerFields: [.xTestIdentifier: testIdentifier])
    return AlphaVantage(session: URLSession(configuration: config), requestModifiers: [APIKeyModifier(apiKey: "demo"), identifierModifier])
  }
}

extension MockURLProtocol {
  /// Answers the next request tagged with `identifier` with a fixture from `TestData`.
  ///
  /// - Parameters:
  ///   - name: Fixture file name without its extension.
  ///   - fileExtension: `json` (the default) or `csv`; also sets the response's content type.
  ///   - identifier: The test identifier the request carries.
  ///   - onRequest: Called with the intercepted request before responding.
  /// - Throws: `URLError(.badURL)` if `identifier` is not a valid test identifier.
  static func respond(withFixture name: String, extension fileExtension: String = "json", forIdentifier identifier: String,
                      onRequest: (@Sendable (URLRequest) -> Void)? = nil) async throws
  {
    try await setRequestHandler({ request in
      onRequest?(request)
      let url = try request.url ?? { throw URLError(.badURL) }()
      let data = try Bundle.module.mockData(forResource: name, withExtension: fileExtension, subdirectory: "TestData")
      let contentType = fileExtension == "csv" ? "text/csv" : "application/json"
      return (data, HTTPURLResponse(url: url, statusCode: 200, headerFields: [HTTPField(name: .contentType, value: contentType)]))
    }, forIdentifier: identifier)
  }
}
