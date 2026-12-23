//
//  ResponseDataTransformerTests.swift
//
//  Decodes fixtures through each request's `responseDataTransformer`.
//

@testable import AlphaVantage
import Foundation
import Testing

struct ResponseDataTransformerTests {
  private func fixture(_ name: String) throws -> Data {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "TestData"))
    return try Data(contentsOf: url)
  }

  @Test func globalQuoteUnwrapsQuote() throws {
    let quote = try GlobalQuoteRequest(symbol: "IBM").responseDataTransformer(fixture("GlobalQuote"))
    #expect(quote.symbol == "IBM")
  }

  @Test func symbolSearchUnwrapsBestMatches() throws {
    let matches = try SymbolSearchRequest(query: "tencent").responseDataTransformer(fixture("SymbolSearch"))
    #expect(matches.first?.symbol == "TCEHY")
  }

  @Test func timeSeriesDecode() throws {
    #expect(try TimeSeriesDailyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesDaily")).metadata.symbol == "AAPL")
    #expect(try TimeSeriesWeeklyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesWeekly")).metadata.symbol == "AAPL")
    #expect(try TimeSeriesMonthlyRequest(symbol: "AAPL").responseDataTransformer(fixture("TimeSeriesMonthly")).metadata.symbol == "AAPL")
    let intraday = try TimeSeriesIntradayRequest<TimeSeriesIntraday5Min>(symbol: "AAPL", interval: .fiveMinutes)
      .responseDataTransformer(fixture("TimeSeriesIntraday5min"))
    #expect(intraday.timeSeries.count == 100)
  }

  @Test func defaultDecodableTransformer() throws {
    let status = try GlobalMarketStatusRequest().responseDataTransformer(fixture("GlobalMarketStatus"))
    #expect(!status.markets.isEmpty)
  }
}
