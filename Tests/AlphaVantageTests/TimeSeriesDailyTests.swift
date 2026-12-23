//
//  TimeSeriesDailyTests.swift
//
//  Created by Waqar Malik on 11/18/23.
//

@testable import AlphaVantage
import HTTPRequestable
import HTTPTypes
import MockURLProtocol
import OSLog
import XCTest

final class TimeSeriesDailyTests: XCTestCase {
  var api: AlphaVantage?
  let testIdentifier = UUID().uuidString

  override func setUpWithError() throws {
    api = .mocked(testIdentifier: testIdentifier)
  }

  override func tearDownWithError() throws {
    api = nil
  }

  func testDecodeTimeSeriesDaily() throws {
    guard let url = Bundle.module.url(forResource: "TimeSeriesDaily", withExtension: "json", subdirectory: "TestData") else {
      throw URLError(.fileDoesNotExist)
    }
    let data = try Data(contentsOf: url)
    let decoder = JSONDecoder()
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    decoder.dateDecodingStrategy = .formatted(formatter)
    let timeSeriesDaily = try decoder.decode(TimeSeriesDaily.self, from: data)
    let metadata = timeSeriesDaily.metadata
    XCTAssertEqual(metadata.symbol, "AAPL")
    XCTAssertEqual(timeSeriesDaily.timeSeries.count, 100)
  }

  func testTimeSeriesDaily() async throws {
    let symbol = "AAPL"
    try await MockURLProtocol.respond(withFixture: "TimeSeriesDaily", forIdentifier: testIdentifier)

    let daily = try await api?.timeSeriesDaily(symbol: symbol)
    XCTAssertNotNil(daily)
    XCTAssertEqual(daily?.timeSeries.count, 100)
    XCTAssertEqual(daily?.metadata.symbol, symbol)
  }
}
