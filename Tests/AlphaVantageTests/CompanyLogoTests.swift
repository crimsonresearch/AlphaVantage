//
//  CompanyLogoTests.swift
//
//  COMPANY_LOGO request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=COMPANY_LOGO&symbol=IBM&apikey=demo (fetched 2026-12-18), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct CompanyLogoTests {
  private static let fields = [
    "symbol": "IBM",
    "logo_url_png": "https://cdn.alphavantage.co/logos/IBM.png",
    "logo_url_svg": "https://cdn.alphavantage.co/logos/IBM.svg",
  ]

  private func decode(_ fields: [String: String]) throws -> CompanyLogo {
    try CompanyLogoRequest(symbol: "IBM").responseDataTransformer(JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: CompanyLogoRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "COMPANY_LOGO"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesFixture() throws {
    let data = try Bundle.module.mockData(forResource: "CompanyLogoIBM", withExtension: "json", subdirectory: "TestData")
    let logo = try CompanyLogoRequest(symbol: "IBM").responseDataTransformer(data)
    #expect(logo.symbol == "IBM")
    #expect(logo.pngURL.absoluteString == "https://cdn.alphavantage.co/logos/IBM.png")
    #expect(logo.svgURL.absoluteString == "https://cdn.alphavantage.co/logos/IBM.svg")
  }

  @Test(arguments: ["symbol", "logo_url_png", "logo_url_svg"])
  func missingFieldFailsDecoding(field: String) {
    var fields = Self.fields
    fields[field] = nil
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test(arguments: ["logo_url_png", "logo_url_svg"], ["", "None", "/logos/IBM.png", "http://cdn.alphavantage.co/logos/IBM.png", "file:///etc/hosts"])
  func invalidURLFailsDecoding(field: String, value: String) {
    var fields = Self.fields
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test func roundTripsInAlphaVantageShape() throws {
    let encoded = try JSONEncoder().encode(decode(Self.fields))
    #expect(try JSONDecoder().decode([String: String].self, from: encoded) == Self.fields)
  }

  @Test func clientFetchesLogo() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "CompanyLogoIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let logo = try await AlphaVantage.mocked(testIdentifier: testIdentifier).companyLogo(symbol: "IBM")
    #expect(logo.symbol == "IBM")
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "COMPANY_LOGO")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
