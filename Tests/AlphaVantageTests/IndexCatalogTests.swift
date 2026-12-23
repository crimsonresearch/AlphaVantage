//
//  IndexCatalogTests.swift
//
//  INDEX_CATALOG request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=INDEX_CATALOG&apikey=demo (2026-11-23), full response.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct IndexCatalogTests {
  private func decodeFixture() throws -> [MarketIndex: String] {
    let data = try Bundle.module.mockData(forResource: "IndexCatalog", withExtension: "json", subdirectory: "TestData")
    return try IndexCatalogRequest().responseDataTransformer(data)
  }

  @Test func requestSendsOnlyFunction() throws {
    let items = try URLComponents(url: IndexCatalogRequest().url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "INDEX_CATALOG")])
  }

  @Test func decodesFullCatalog() throws {
    let catalog = try decodeFixture()
    #expect(catalog.count == 327)
    #expect(catalog.values.allSatisfy { !$0.isEmpty })
  }

  @Test func includesEveryMarketIndexConstant() throws {
    let catalog = try decodeFixture()
    #expect(catalog[.dji] == "Dow Jones Industrial Average")
    #expect(catalog[.spx] == "S&P 500 INDEX")
    #expect(catalog[.comp] == "NASDAQ Composite Index")
    #expect(catalog[.ndx] == "NASDAQ-100 Index")
    #expect(catalog[.vix] == "Cboe Volatility Index")
    #expect(catalog[.rut] == "Russell 2000 Index")
    #expect(catalog["DJS"] == "DJX SOQ")
    #expect(catalog["VVIX"] == "Cboe VIX of VIX Index")
  }

  @Test(arguments: ["IndexDataDJIWeekly", "IndexDataSPXWeekly", "IndexDataCOMPWeekly", "IndexDataNDXWeekly",
                    "IndexDataVIXWeekly", "IndexDataRUTWeekly", "IndexDataDJSWeekly"])
  func namesMatchIndexData(fixture: String) throws {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    let series = try IndexDataRequest(symbol: .dji, interval: .weekly).responseDataTransformer(data)
    #expect(try decodeFixture()[series.symbol] == series.name)
  }

  @Test func namesAreKeptExactly() throws {
    // Alpha Vantage's own spacing, unaltered.
    let catalog = try decodeFixture()
    #expect(catalog["SPG100"] == "S&P Global 100  C ")
    #expect(catalog["SISIN"] == "S&P Industrial  Select Sector Index Settlement")
  }

  @Test func includesAlphaVantageTestEntries() throws {
    // The catalog lists placeholder symbols; callers presenting it may want to filter these.
    let catalog = try decodeFixture()
    #expect(catalog["DNU3457"] == "Test Symbol")
    #expect(catalog["SPTST"] == "S&P TEST INDEX")
  }

  @Test(arguments: [#"{"DJI": 1}"#, #"["DJI"]"#, #"{"": "Blank"}"#, #"{"  ": "Blank"}"#])
  func malformedCatalogFailsDecoding(json: String) {
    #expect(throws: DecodingError.self) {
      try IndexCatalogRequest().responseDataTransformer(Data(json.utf8))
    }
  }

  @Test(arguments: ["Information", "Note", "Error Message"])
  func noticeThrowsWithItsMessage(key: String) {
    // A notice is string-to-string too, so without this check it would decode as a one-entry catalog.
    let message = "Please query the demo URLs at no more than 2 requests per second."
    let data = Data(#"{"\#(key)": "\#(message)"}"#.utf8)
    do {
      let catalog = try IndexCatalogRequest().responseDataTransformer(data)
      Issue.record("Decoded a notice as a catalog: \(catalog)")
    } catch let error as AlphaVantageError {
      #expect(error.localizedDescription.contains(message))
    } catch {
      Issue.record("Unexpected error: \(error)")
    }
  }

  @Test func clientSurfacesNotice() async throws {
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.setRequestHandler({ request in
      let url = try #require(request.url)
      let body = Data(#"{"Information": "Thank you for using Alpha Vantage!"}"#.utf8)
      return (body, HTTPURLResponse(url: url, statusCode: 200, headerFields: [.contentType(.json)]))
    }, forIdentifier: testIdentifier)
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    await #expect(throws: AlphaVantageError.self) { try await api.indexCatalog() }
  }

  @Test func clientFetchesCatalog() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "IndexCatalog", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let catalog = try await api.indexCatalog()
    #expect(catalog.count == 327)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(Set(items.map(\.name)) == ["function", "apikey"])
  }
}
