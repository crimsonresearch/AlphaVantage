//
//  AnalyticsFixedWindowTests.swift
//
//  ANALYTICS_FIXED_WINDOW request, decoding and client.
//  Fixtures (fetched 2026-11-23):
//    AnalyticsFixedWindow:      the documented example (AAPL, MSFT, IBM; 2023-07-01 to 2023-08-31; DAILY; close;
//                               MEAN, STDDEV, CORRELATION).
//    AnalyticsFixedWindowError: the same request with every calculation, which the demo key refuses. The demo key
//                               only accepts the documented example, so the other metrics' shapes are unconfirmed.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct AnalyticsFixedWindowTests {
  private func items(_ request: AnalyticsFixedWindowRequest) throws -> [URLQueryItem] {
    try URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
  }

  private func decodeFixture() throws -> AnalyticsFixedWindow {
    let data = try Bundle.module.mockData(forResource: "AnalyticsFixedWindow", withExtension: "json", subdirectory: "TestData")
    return try AnalyticsFixedWindowRequest(symbols: ["AAPL"], range: .full, interval: .daily, calculations: [.mean])
      .responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func documentedExampleQuery() throws {
    let request = try AnalyticsFixedWindowRequest(
      symbols: ["AAPL", "MSFT", "IBM"], range: .dates(from: #require(MarketDay("2023-07-01")), to: MarketDay("2023-08-31")),
      interval: .daily, ohlc: .close, calculations: [.mean, .standardDeviation(), .correlation()]
    )
    #expect(try items(request) == [
      URLQueryItem(name: "function", value: "ANALYTICS_FIXED_WINDOW"),
      URLQueryItem(name: "SYMBOLS", value: "AAPL,MSFT,IBM"),
      URLQueryItem(name: "RANGE", value: "2023-07-01"),
      URLQueryItem(name: "RANGE", value: "2023-08-31"),
      URLQueryItem(name: "INTERVAL", value: "DAILY"),
      URLQueryItem(name: "OHLC", value: "close"),
      URLQueryItem(name: "CALCULATIONS", value: "MEAN,STDDEV,CORRELATION"),
    ])
  }

  @Test func ohlcIsOmittedByDefault() throws {
    let request = try AnalyticsFixedWindowRequest(symbols: ["IBM"], range: .full, interval: .weekly, calculations: [.max])
    #expect(try items(request).contains { $0.name == "OHLC" } == false)
  }

  @Test(arguments: [
    (AnalyticsRange.full, ["full"]),
    (.trailing(6, .month), ["6month"]),
    (.trailing(2, .year), ["2year"]),
    (.trailing(30, .minute), ["30minute"]),
    (.dates(from: MarketDay("2023-07-01")!), ["2023-07-01"]),
    (.month(YearMonth(year: 2020, month: 12)!), ["2020-12"]),
    (.day(MarketDay("2020-12-06")!), ["2020-12-06"]),
    (.raw("2020-12-01T00:04:00", "2020-12-06T23:59:59"), ["2020-12-01T00:04:00", "2020-12-06T23:59:59"]),
  ])
  func rangeValues(range: AnalyticsRange, expected: [String]) throws {
    let request = try AnalyticsFixedWindowRequest(symbols: ["IBM"], range: range, interval: .daily, calculations: [.mean])
    #expect(try items(request).filter { $0.name == "RANGE" }.map(\.value) == expected)
  }

  @Test func everyCalculationAndOption() throws {
    let calculations: [AnalyticsCalculation] = [
      .min, .max, .mean, .median, .cumulativeReturn, .variance(), .variance(annualized: true),
      .standardDeviation(annualized: true), .maxDrawdown, .histogram(), .histogram(bins: 20), .autocorrelation(),
      .autocorrelation(lag: 2), .covariance(annualized: true), .correlation(), .correlation(method: .kendall),
      .correlation(method: .spearman),
    ]
    let request = try AnalyticsFixedWindowRequest(symbols: ["IBM"], range: .full, interval: .daily, calculations: calculations)
    #expect(try items(request).first { $0.name == "CALCULATIONS" }?.value == [
      "MIN", "MAX", "MEAN", "MEDIAN", "CUMULATIVE_RETURN", "VARIANCE", "VARIANCE(annualized=True)",
      "STDDEV(annualized=True)", "MAX_DRAWDOWN", "HISTOGRAM", "HISTOGRAM(bins=20)", "AUTOCORRELATION",
      "AUTOCORRELATION(lag=2)", "COVARIANCE(annualized=True)", "CORRELATION", "CORRELATION(method=KENDALL)",
      "CORRELATION(method=SPEARMAN)",
    ].joined(separator: ","))
  }

  @Test(arguments: AnalyticsInterval.allCases)
  func intervalValues(interval: AnalyticsInterval) throws {
    let request = try AnalyticsFixedWindowRequest(symbols: ["IBM"], range: .full, interval: interval, calculations: [.mean])
    #expect(try items(request).first { $0.name == "INTERVAL" }?.value == interval.rawValue)
  }

  @Test func acceptsFiftySymbols() throws {
    _ = try AnalyticsFixedWindowRequest(symbols: (1 ... 50).map { "S\($0)" }, range: .full, interval: .daily, calculations: [.mean])
  }

  @Test func rejectsInvalidParameters() throws {
    let start = try #require(MarketDay("2023-08-31")), end = try #require(MarketDay("2023-07-01"))
    let invalid: [() throws -> AnalyticsFixedWindowRequest] = [
      { try .init(symbols: [], range: .full, interval: .daily, calculations: [.mean]) },
      { try .init(symbols: (1 ... 51).map { "S\($0)" }, range: .full, interval: .daily, calculations: [.mean]) },
      { try .init(symbols: ["AAPL,MSFT"], range: .full, interval: .daily, calculations: [.mean]) },
      { try .init(symbols: [" "], range: .full, interval: .daily, calculations: [.mean]) },
      { try .init(symbols: ["IBM"], range: .full, interval: .daily, calculations: []) },
      { try .init(symbols: ["IBM"], range: .trailing(0, .day), interval: .daily, calculations: [.mean]) },
      { try .init(symbols: ["IBM"], range: .dates(from: start, to: end), interval: .daily, calculations: [.mean]) },
      { try .init(symbols: ["IBM"], range: .raw(" "), interval: .daily, calculations: [.mean]) },
      { try .init(symbols: ["IBM"], range: .full, interval: .daily, calculations: [.histogram(bins: 0)]) },
      { try .init(symbols: ["IBM"], range: .full, interval: .daily, calculations: [.autocorrelation(lag: -1)]) },
    ]
    for build in invalid {
      #expect(throws: AlphaVantageError.self) { try build() }
    }
  }

  // MARK: - Decoding

  @Test func decodesMetadata() throws {
    let metadata = try decodeFixture().metadata
    // Not in the requested order (AAPL, MSFT, IBM); the order Alpha Vantage returns is not guaranteed.
    #expect(metadata.symbols == ["AAPL", "IBM", "MSFT"])
    // The first trading day in the range, not the requested 2023-07-01.
    #expect(metadata.minDate == "2023-07-03")
    #expect(metadata.maxDate == "2023-08-31")
    #expect(metadata.ohlc == "Close")
    #expect(metadata.interval == "DAILY")
  }

  @Test func decodesPerSymbolValues() throws {
    let result = try decodeFixture()
    #expect(result.values(for: .mean) == ["AAPL": -0.0004591101507972854, "IBM": 0.0025422876074108706, "MSFT": -0.0005772663739571029])
    // Found by base name even when requested with options.
    #expect(result.values(for: .standardDeviation(annualized: true))?["IBM"] == 0.007436311891614325)
    #expect(result.values(for: .median) == nil)
    #expect(result.values(for: .correlation()) == nil)
  }

  @Test func decodesCorrelationMatrix() throws {
    let matrix = try #require(decodeFixture().matrix(for: .correlation()))
    #expect(matrix.symbols == ["AAPL", "IBM", "MSFT"])
    #expect(matrix.lowerTriangle == [[1.0], [0.0342698827, 1.0], [0.3810754257, -0.0583508133, 1.0]])
    #expect(matrix.value("AAPL", "AAPL") == 1)
    #expect(matrix.value("MSFT", "AAPL") == 0.3810754257)
    #expect(matrix.value("AAPL", "MSFT") == 0.3810754257)
    #expect(matrix.value("IBM", "MSFT") == -0.0583508133)
    #expect(matrix.value("AAPL", "TSLA") == nil)
  }

  @Test func keepsEveryResultAsReceived() throws {
    let result = try decodeFixture()
    #expect(Set(result.calculations.keys) == ["MEAN", "STDDEV", "CORRELATION"])
    #expect(result.result(for: .mean)?.object?["AAPL"]?.number == -0.0004591101507972854)
  }

  @Test func matrixRejectsWrongShape() {
    #expect(AnalyticsMatrix(symbols: ["A", "B"], lowerTriangle: [[1], [0.5]]) == nil)
    #expect(AnalyticsMatrix(symbols: ["A"], lowerTriangle: [[1], [0.5, 1]]) == nil)
  }

  @Test func analyticsValueDecodesEveryJSONKind() throws {
    let json = #"{"n": 1.5, "s": "x", "b": true, "a": [1, null], "o": {"k": -2}}"#
    let value = try JSONDecoder().decode(AnalyticsValue.self, from: Data(json.utf8))
    #expect(value == .object(["n": .number(1.5), "s": .string("x"), "b": .bool(true), "a": .array([.number(1), .null]),
                              "o": .object(["k": .number(-2)])]))
  }

  @Test func roundTrips() throws {
    let result = try decodeFixture()
    #expect(try JSONDecoder().decode(AnalyticsFixedWindow.self, from: JSONEncoder().encode(result)) == result)
  }

  // MARK: - Errors

  @Test func analyticsErrorIsDetected() throws {
    let data = try Bundle.module.mockData(forResource: "AnalyticsFixedWindowError", withExtension: "json", subdirectory: "TestData")
    guard case .errorMessage(let message)? = AlphaVantageNotice.error(in: data) else {
      Issue.record("Not detected as an error")
      return
    }
    #expect(message == "Can only call api with demo api key for approved inputs!")
    #expect(!message.contains("Traceback"))
  }

  @Test func errorKeyAlongsideDataIsNotANotice() {
    #expect(AlphaVantageNotice.error(in: Data(#"{"error": "x", "payload": {}}"#.utf8)) == nil)
  }

  @Test func clientSurfacesAnalyticsError() async throws {
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "AnalyticsFixedWindowError", forIdentifier: testIdentifier)
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    do {
      _ = try await api.analyticsFixedWindow(symbols: ["AAPL"], range: .full, interval: .daily, calculations: [.min])
      Issue.record("Expected an error")
    } catch AlphaVantageError.errorMessage(let message) {
      #expect(message == "Can only call api with demo api key for approved inputs!")
    }
  }

  // MARK: - Client

  @Test func clientSendsRepeatedRangeAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "AnalyticsFixedWindow", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let result = try await api.analyticsFixedWindow(
      symbols: ["AAPL", "MSFT", "IBM"], range: .dates(from: #require(MarketDay("2023-07-01")), to: MarketDay("2023-08-31")),
      interval: .daily, ohlc: .close, calculations: [.mean, .standardDeviation(), .correlation()]
    )
    #expect(result.matrix(for: .correlation()) != nil)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.filter { $0.name == "RANGE" }.map(\.value) == ["2023-07-01", "2023-08-31"])
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
