//
//  SymbolSearchTests.swift
//
//
//  Created by Waqar Malik on 11/9/20.
//

@testable import AlphaVantage
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import os.log
import XCTest

final class SymbolSearchTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeSymbols() throws {
    guard let url = Bundle.module.url(forResource: "Symbols", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let searchResults = try decoder.decode([SearchSymbol].self, from: data)
    XCTAssertEqual(searchResults.count, 11)
  }

  func testDecodeSymbolSearch() throws {
    guard let url = Bundle.module.url(forResource: "SymbolSearch", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let searchResults = try decoder.decode(SymbolSearchResponse.self, from: data)
    XCTAssertEqual(searchResults.bestMatches.count, 6)
  }

  func testSymbolSearch() async throws {
    let symbol = "Tencent"
    try await MockURLProtocol.respond(withFixture: "SymbolSearch", forIdentifier: testIdentifier)

    let symbols = try await api?.symbolSearch(query: symbol)
    XCTAssertNotNil(symbols)
    XCTAssertEqual(symbols?.count, 6)
  }
}
