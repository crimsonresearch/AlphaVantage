//
//  IntradayParametersTests.swift
//
//  Optional TIME_SERIES_INTRADAY parameters.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct IntradayParametersTests {
  private typealias Request = TimeSeriesIntradayRequest<TimeSeriesIntraday5Min>

  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  @Test func optionalParametersAreOmittedByDefault() throws {
    let items = try queryItems(Request(symbol: "IBM", interval: .fiveMinutes).url)
    #expect(items == ["function": "TIME_SERIES_INTRADAY", "symbol": "IBM", "interval": "5min"])
  }

  @Test func allOptionalParameters() throws {
    let request = Request(symbol: "IBM", interval: .fiveMinutes, adjusted: false, extendedHours: false,
                          month: YearMonth(year: 2009, month: 1), outputSize: .full, entitlement: .delayed)
    #expect(try queryItems(request.url) == [
      "function": "TIME_SERIES_INTRADAY", "symbol": "IBM", "interval": "5min",
      "adjusted": "false", "extended_hours": "false", "month": "2009-01",
      "outputsize": "full", "entitlement": "delayed",
    ])
  }

  @Test(arguments: [(true, "true"), (false, "false")])
  func booleansAreSentAsLowercase(value: Bool, expected: String) throws {
    let items = try queryItems(Request(symbol: "IBM", interval: .oneMinute, adjusted: value, extendedHours: value).url)
    #expect(items["adjusted"] == expected)
    #expect(items["extended_hours"] == expected)
  }

  @Test func clientForwardsParameters() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TimeSeriesIntraday5min", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let _: TimeSeriesIntraday5Min = try await api.timeSeriesIntraday(symbol: "IBM", interval: .fiveMinutes,
                                                                     month: YearMonth(year: 2009, month: 1),
                                                                     outputSize: .full)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["month"] == "2009-01")
    #expect(items["outputsize"] == "full")
    #expect(items["adjusted"] == nil)
    #expect(items["apikey"] == "demo")
  }
}

struct YearMonthTests {
  @Test(arguments: [(2009, 1, "2009-01"), (2000, 12, "2000-12"), (2026, 9, "2026-09")])
  func formatsAsYYYYMM(year: Int, month: Int, expected: String) throws {
    #expect(try #require(YearMonth(year: year, month: month)).rawValue == expected)
  }

  @Test(arguments: [(2009, 0), (2009, 13), (999, 1), (10000, 1)])
  func rejectsOutOfRangeValues(year: Int, month: Int) {
    #expect(YearMonth(year: year, month: month) == nil)
  }

  @Test func ordersChronologically() throws {
    #expect(try #require(YearMonth(year: 2009, month: 12)) < #require(YearMonth(year: 2010, month: 1)))
  }
}
