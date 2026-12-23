//
//  DailyParametersTests.swift
//
//  Optional TIME_SERIES_DAILY parameters.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct DailyParametersTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  @Test func outputSizeIsOmittedByDefault() throws {
    let items = try queryItems(TimeSeriesDailyRequest(symbol: "IBM").url)
    #expect(items == ["function": "TIME_SERIES_DAILY", "symbol": "IBM"])
  }

  @Test(arguments: OutputSize.allCases)
  func outputSizeIsSent(outputSize: OutputSize) throws {
    let items = try queryItems(TimeSeriesDailyRequest(symbol: "IBM", outputSize: outputSize).url)
    #expect(items["outputsize"] == outputSize.rawValue)
  }

  @Test(arguments: ["TSCO.LON", "SHOP.TRT", "GPV.TRV", "MBG.DEX", "RELIANCE.BSE", "600104.SHH", "000002.SHZ"])
  func exchangeSuffixedSymbols(symbol: String) throws {
    let url = try TimeSeriesDailyRequest(symbol: symbol, outputSize: .full).url
    #expect(queryItems(url)["symbol"] == symbol)
    #expect(url.absoluteString.contains("symbol=\(symbol)"))
  }

  @Test func clientForwardsOutputSize() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TimeSeriesDaily", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let series = try await api.timeSeriesDaily(symbol: "AAPL", outputSize: .full)
    #expect(series.metadata.symbol == "AAPL")
    let items = queryItems(captured.withLock { $0 })
    #expect(items["outputsize"] == "full")
    #expect(items["apikey"] == "demo")
  }
}
