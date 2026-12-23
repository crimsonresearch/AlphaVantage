//
//  TimeSeriesWeeklyTests.swift
//
//
//  Created by Waqar Malik on 11/18/23.
//

@testable import AlphaVantage
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import OSLog
import XCTest

final class TimeSeriesWeeklyTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeTimeSeriesWeekly() throws {
    guard let url = Bundle.module.url(forResource: "TimeSeriesWeekly", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let timeSeries = try decoder.decode(TimeSeriesWeekly.self, from: data)
    let metadata = timeSeries.metadata
    XCTAssertEqual(metadata.symbol, "AAPL")
    XCTAssertEqual(timeSeries.timeSeries.count, 1254)
  }

  func testTimeSeriesWeekly() async throws {
    let symbol = "AAPL"
    try await MockURLProtocol.respond(withFixture: "TimeSeriesWeekly", forIdentifier: testIdentifier)

    let weekly = try await api?.timeSeriesWeekly(symbol: symbol)
    XCTAssertNotNil(weekly)
    XCTAssertEqual(weekly?.timeSeries.count, 1254)
    XCTAssertEqual(weekly?.metadata.symbol, symbol)
  }
}
