//
//  Test.m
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

final class GlobalQuoteTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeGlobalQuoteResponse() throws {
    guard let url = Bundle.module.url(forResource: "GlobalQuote", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let quoteReponse = try decoder.decode(GlobalQuoteResponse.self, from: data)
    let quote = quoteReponse.globalQuote
    XCTAssertEqual(quote.symbol, "IBM")
    XCTAssertEqual(quote.high, Decimal(153.5000))
    XCTAssertEqual(quote.volume, 4421337)
    XCTAssertEqual(quote.previousClose, Decimal(153.0600))
    XCTAssertEqual(quote.change, Decimal(-0.1700))
    XCTAssertEqual(quote.changePercent, -0.001111)
  }

  func testGlobalQuote() async throws {
    let symbol = "IBM"
    try await MockURLProtocol.respond(withFixture: "GlobalQuote", forIdentifier: testIdentifier)

    let quote = try await api?.globalQuote(symbol: symbol)
    XCTAssertNotNil(quote)
    XCTAssertEqual(quote?.symbol, symbol)
  }
}
