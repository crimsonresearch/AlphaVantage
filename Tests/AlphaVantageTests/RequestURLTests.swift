//
//  RequestURLTests.swift
//
//  Verifies request URLs built through HTTPRequestable's `HTTPRequestConfigurable`.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct RequestURLTests {
  private func queryItems(_ url: URL) -> [String: String] {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  @Test func globalQuoteURL() throws {
    let url = try GlobalQuoteRequest(symbol: "IBM").url
    #expect(url.scheme == "https")
    #expect(url.host() == "www.alphavantage.co")
    #expect(url.path() == "/query")
    #expect(queryItems(url) == ["function": "GLOBAL_QUOTE", "symbol": "IBM"])
  }

  @Test func intradayURL() throws {
    let url = try TimeSeriesIntradayRequest<TimeSeriesIntraday5Min>(symbol: "AAPL", interval: .fiveMinutes).url
    #expect(url.path() == "/query")
    #expect(queryItems(url) == ["function": "TIME_SERIES_INTRADAY", "symbol": "AAPL", "interval": "5min"])
  }

  @Test func symbolSearchURL() throws {
    let url = try SymbolSearchRequest(query: "tesco").url
    #expect(queryItems(url) == ["function": "SYMBOL_SEARCH", "keywords": "tesco"])
  }

  @Test func marketStatusURL() throws {
    let url = try GlobalMarketStatusRequest().url
    #expect(queryItems(url) == ["function": "MARKET_STATUS"])
  }

  @Test(arguments: [
    (try? TimeSeriesDailyRequest(symbol: "IBM").url, "TIME_SERIES_DAILY"),
    (try? TimeSeriesWeeklyRequest(symbol: "IBM").url, "TIME_SERIES_WEEKLY"),
    (try? TimeSeriesMonthlyRequest(symbol: "IBM").url, "TIME_SERIES_MONTHLY"),
    (try? TopGainersLosersRequest().url, "TOP_GAINERS_LOSERS"),
  ])
  func functionQueryItem(url: URL?, function: String) throws {
    let url = try #require(url)
    #expect(url.path() == "/query")
    #expect(queryItems(url)["function"] == function)
  }

  @Test func requestsUseGET() throws {
    let request = try TimeSeriesDailyRequest(symbol: "IBM").httpRequest
    #expect(request.method == .get)
  }
}
