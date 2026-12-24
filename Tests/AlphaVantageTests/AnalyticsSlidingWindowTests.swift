//
//  AnalyticsSlidingWindowTests.swift
//
//  ANALYTICS_SLIDING_WINDOW request, decoding and client.
//  Fixture: the documented example (AAPL, IBM; RANGE=2month; DAILY; close; WINDOW_SIZE=20;
//  MEAN, STDDEV(annualized=True)), fetched 2026-11-23.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct AnalyticsSlidingWindowTests {
  private func items(_ request: AnalyticsSlidingWindowRequest) throws -> [URLQueryItem] {
    try URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
  }

  private func decodeFixture() throws -> AnalyticsSlidingWindow {
    let data = try Bundle.module.mockData(forResource: "AnalyticsSlidingWindow", withExtension: "json", subdirectory: "TestData")
    return try AnalyticsSlidingWindowRequest(symbols: ["AAPL"], range: .full, interval: .daily, windowSize: 20,
                                             calculations: [.mean]).responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func documentedExampleQuery() throws {
    let request = try AnalyticsSlidingWindowRequest(symbols: ["AAPL", "IBM"], range: .trailing(2, .month), interval: .daily,
                                                    ohlc: .close, windowSize: 20,
                                                    calculations: [.mean, .standardDeviation(annualized: true)])
    #expect(try items(request) == [
      URLQueryItem(name: "function", value: "ANALYTICS_SLIDING_WINDOW"),
      URLQueryItem(name: "SYMBOLS", value: "AAPL,IBM"),
      URLQueryItem(name: "RANGE", value: "2month"),
      URLQueryItem(name: "INTERVAL", value: "DAILY"),
      URLQueryItem(name: "OHLC", value: "close"),
      URLQueryItem(name: "WINDOW_SIZE", value: "20"),
      URLQueryItem(name: "CALCULATIONS", value: "MEAN,STDDEV(annualized=True)"),
    ])
  }

  @Test func windowSizeBoundary() throws {
    _ = try AnalyticsSlidingWindowRequest(symbols: ["IBM"], range: .full, interval: .daily, windowSize: 10, calculations: [.mean])
    #expect(throws: AlphaVantageError.self) {
      try AnalyticsSlidingWindowRequest(symbols: ["IBM"], range: .full, interval: .daily, windowSize: 9, calculations: [.mean])
    }
  }

  @Test(arguments: [AnalyticsCalculation.min, .max, .maxDrawdown, .histogram(), .autocorrelation()])
  func rejectsUnsupportedCalculations(calculation: AnalyticsCalculation) {
    #expect(!calculation.supportsSlidingWindow)
    #expect(throws: AlphaVantageError.self) {
      try AnalyticsSlidingWindowRequest(symbols: ["IBM"], range: .full, interval: .daily, windowSize: 20, calculations: [.mean, calculation])
    }
  }

  @Test(arguments: [AnalyticsCalculation.mean, .median, .cumulativeReturn, .variance(annualized: true), .standardDeviation(),
                    .covariance(), .correlation(method: .spearman)])
  func acceptsSupportedCalculations(calculation: AnalyticsCalculation) throws {
    #expect(calculation.supportsSlidingWindow)
    _ = try AnalyticsSlidingWindowRequest(symbols: ["IBM", "AAPL"], range: .full, interval: .daily, windowSize: 20,
                                          calculations: [calculation])
  }

  @Test func sharedValidationApplies() {
    #expect(throws: AlphaVantageError.self) {
      try AnalyticsSlidingWindowRequest(symbols: [], range: .full, interval: .daily, windowSize: 20, calculations: [.mean])
    }
    #expect(throws: AlphaVantageError.self) {
      try AnalyticsSlidingWindowRequest(symbols: ["IBM"], range: .full, interval: .daily, windowSize: 20, calculations: [])
    }
  }

  // MARK: - Decoding

  @Test func decodesMetadata() throws {
    let metadata = try decodeFixture().metadata
    // Neither the requested order (AAPL, IBM) nor sorted.
    #expect(metadata.symbols == ["IBM", "AAPL"])
    #expect(metadata.windowSize == 20)
    #expect(metadata.minDate == "2026-09-23")
    #expect(metadata.maxDate == "2026-11-23")
    #expect(metadata.ohlc == "Close")
    #expect(metadata.interval == "DAILY")
  }

  @Test func decodesRunningMean() throws {
    let mean = try #require(decodeFixture().runningValues(for: .mean))
    #expect(Set(mean.keys) == ["IBM", "AAPL"])
    #expect(mean["IBM"]?.count == 24)
    #expect(mean["IBM"]?["2026-10-21"] == 0.004023441378071979)
    #expect(mean["AAPL"]?["2026-10-21"] == 0.001077197622122944)
  }

  @Test func upperCasedKeyIsFound() throws {
    // Requested as STDDEV(annualized=True), returned as STDDEV(ANNUALIZED=TRUE).
    let result = try decodeFixture()
    #expect(result.calculations.keys.contains("STDDEV(ANNUALIZED=TRUE)"))
    let stddev = try #require(result.runningValues(for: .standardDeviation(annualized: true)))
    #expect(stddev["IBM"]?["2026-10-21"] == 0.2780348294446759)
    #expect(stddev["AAPL"]?["2026-10-22"] == 0.16695884996856017)
    #expect(result.result(for: .standardDeviation(annualized: true))?.object?["params"]?.object?["annualized"]?.string == "true")
  }

  @Test func windowStartsMatchTheWindowSize() throws {
    let result = try decodeFixture()
    let starts = try #require(result.windowStarts(for: .mean))
    #expect(starts["2026-10-21"] == "2026-09-23")
    #expect(starts["2026-11-23"] == "2026-10-26")
    #expect(try Set(starts.keys) == Set(#require(result.runningValues(for: .mean)?["IBM"]).keys))
    #expect(result.windowStarts(for: .standardDeviation(annualized: true)) == starts)
  }

  @Test func missingCalculationIsNil() throws {
    let result = try decodeFixture()
    #expect(result.runningValues(for: .median) == nil)
    #expect(result.windowStarts(for: .correlation()) == nil)
  }

  @Test func roundTrips() throws {
    let result = try decodeFixture()
    #expect(try JSONDecoder().decode(AnalyticsSlidingWindow.self, from: JSONEncoder().encode(result)) == result)
  }

  @Test func fixedWindowLookupIgnoresCaseToo() {
    let result = AnalyticsFixedWindow(
      metadata: .init(symbols: ["IBM"], minDate: "", maxDate: "", ohlc: "Close", interval: "DAILY"),
      calculations: ["VARIANCE(ANNUALIZED=TRUE)": .object(["IBM": .number(0.04)])]
    )
    #expect(result.values(for: .variance(annualized: true)) == ["IBM": 0.04])
    #expect(result.metadata.windowSize == nil)
  }

  // MARK: - Client

  @Test func clientSendsWindowSizeAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "AnalyticsSlidingWindow", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let result = try await api.analyticsSlidingWindow(symbols: ["AAPL", "IBM"], range: .trailing(2, .month), interval: .daily,
                                                      ohlc: .close, windowSize: 20,
                                                      calculations: [.mean, .standardDeviation(annualized: true)])
    #expect(result.runningValues(for: .mean)?.count == 2)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "WINDOW_SIZE", value: "20")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
