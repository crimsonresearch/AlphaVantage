//
//  GlobalMarketStatusTests.swift
//
//
//  Created by Waqar Malik on 11/19/23.
//

@testable import AlphaVantage
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import OSLog
import XCTest

final class GlobalMarketStatusTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeGlobalMarketStatus() throws {
    guard let url = Bundle.module.url(forResource: "GlobalMarketStatus", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let globalMarketStatus = try decoder.decode(GlobalMarketStatus.self, from: data)
    XCTAssertNotNil(globalMarketStatus)
    XCTAssertEqual(globalMarketStatus.markets.count, 16)
  }

  func testGlobalMarketStatus() async throws {
    try await MockURLProtocol.respond(withFixture: "GlobalMarketStatus", forIdentifier: testIdentifier)

    let markets = try await api?.globalMarketStatus()
    XCTAssertNotNil(markets)
    XCTAssertEqual(markets?.count, 16)
  }
}
