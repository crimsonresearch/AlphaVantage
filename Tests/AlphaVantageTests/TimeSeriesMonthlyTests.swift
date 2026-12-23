//
//  TimeSeriesMonthlyTests.swift
//
//  Created by Waqar Malik on 11/18/23.
//

@testable import AlphaVantage
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import OSLog
import XCTest

final class TimeSeriesMonthlyTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeTimeSeriesMonthly() throws {
    guard let url = Bundle.module.url(forResource: "TimeSeriesMonthly", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let timeSeries = try decoder.decode(TimeSeriesMonthly.self, from: data)
    let metadata = timeSeries.metadata
    XCTAssertEqual(metadata.symbol, "AAPL")
    XCTAssertEqual(timeSeries.timeSeries.count, 288)
  }

  func testTimeSeriesMonthly() async throws {
    let symbol = "AAPL"
    try await MockURLProtocol.respond(withFixture: "TimeSeriesMonthly", forIdentifier: testIdentifier)

    let monthly = try await api?.timeSeriesMonthly(symbol: symbol)
    XCTAssertNotNil(monthly)
    XCTAssertEqual(monthly?.timeSeries.count, 288)
    XCTAssertEqual(monthly?.metadata.symbol, symbol)
  }
}
