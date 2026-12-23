//
//  TimeSeriesMonthlyAdjustedTests.swift
//
//  TIME_SERIES_MONTHLY_ADJUSTED request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=TIME_SERIES_MONTHLY_ADJUSTED&symbol=IBM&apikey=demo (2026-11-20).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct TimeSeriesMonthlyAdjustedTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> TimeSeriesMonthlyAdjusted {
    let data = try Bundle.module.mockData(forResource: "TimeSeriesMonthlyAdjusted", withExtension: "json", subdirectory: "TestData")
    return try TimeSeriesMonthlyAdjustedRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test(arguments: ["IBM", "TSCO.LON"])
  func requestURL(symbol: String) throws {
    let items = try queryItems(TimeSeriesMonthlyAdjustedRequest(symbol: symbol).url)
    #expect(items == ["function": "TIME_SERIES_MONTHLY_ADJUSTED", "symbol": symbol])
  }

  @Test func decodesMetadata() throws {
    let metadata = try decodeFixture().metadata
    #expect(metadata.information == "Monthly Adjusted Prices and Volumes")
    #expect(metadata.symbol == "IBM")
    #expect(metadata.timeZone == TimeZone(identifier: "US/Eastern"))
    #expect(metadata.lastRefreshed == ISO8601DateFormatter().date(from: "2026-11-20T05:00:00Z"))
  }

  @Test func decodesFullHistory() throws {
    let series = try decodeFixture()
    #expect(series.timeSeries.count == 324)
    let months = series.timeSeries.keys.sorted()
    #expect(months.first == "1999-12-31")
    #expect(months.last == "2026-11-20")
  }

  @Test func decodesBars() throws {
    let series = try decodeFixture()
    let latest = try #require(series.timeSeries["2026-11-20"])
    #expect(latest.open == Decimal(string: "258.12"))
    #expect(latest.close == Decimal(string: "224.44"))
    #expect(latest.adjustedClose == Decimal(string: "224.44"))
    #expect(latest.volume == 64107650)
    #expect(latest.dividendAmount == Decimal(string: "1.69"))

    let august = try #require(series.timeSeries["2026-08-31"])
    #expect(august.close == Decimal(string: "233.87"))
    #expect(august.adjustedClose == Decimal(string: "232.2648"))
    #expect(august.dividendAmount == Decimal(string: "1.69"))

    let oldest = try #require(series.timeSeries["1999-12-31"])
    #expect(oldest.close == Decimal(string: "107.87"))
    #expect(oldest.adjustedClose == Decimal(string: "51.8914"))
    #expect(oldest.dividendAmount == 0)
  }

  @Test func dividendMonthCount() throws {
    #expect(try decodeFixture().timeSeries.values.filter { $0.dividendAmount > 0 }.count == 108)
  }

  @Test func adjustedCloseNeverExceedsClose() throws {
    // IBM has only paid dividends and split forward, so adjustment can only lower historical closes.
    for (month, bar) in try decodeFixture().timeSeries {
      #expect(bar.adjustedClose <= bar.close, "\(month): adjusted close above close")
      #expect(bar.adjustedClose > 0, "\(month): non-positive adjusted close")
    }
  }

  @Test func rawFieldsMatchUnadjustedMonthlySeries() throws {
    // Both fixtures were fetched on 2026-11-20 for IBM.
    let raw = try TimeSeriesMonthlyRequest(symbol: "IBM").responseDataTransformer(
      Bundle.module.mockData(forResource: "TimeSeriesMonthlyIBM", withExtension: "json", subdirectory: "TestData")
    )
    let adjusted = try decodeFixture()
    #expect(Set(raw.timeSeries.keys) == Set(adjusted.timeSeries.keys))
    for (month, bar) in adjusted.timeSeries {
      let plain = try #require(raw.timeSeries[month])
      #expect(bar.open == plain.open && bar.high == plain.high && bar.low == plain.low, "\(month)")
      #expect(bar.close == plain.close && bar.volume == plain.volume, "\(month)")
    }
  }

  @Test func clientFetchesSeries() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TimeSeriesMonthlyAdjusted", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let series = try await api.timeSeriesMonthlyAdjusted(symbol: "IBM")
    #expect(series.timeSeries.count == 324)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "TIME_SERIES_MONTHLY_ADJUSTED")
    #expect(items["symbol"] == "IBM")
    #expect(items["apikey"] == "demo")
  }
}
