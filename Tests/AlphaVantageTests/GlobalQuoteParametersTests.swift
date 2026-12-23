//
//  GlobalQuoteParametersTests.swift
//
//  GLOBAL_QUOTE parameters and decoding of current responses.
//  Fixtures (2026-11-20):
//    GlobalQuoteIBM: https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=IBM&apikey=demo
//    GlobalQuoteSHZ: https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=300135.SHZ&apikey=demo
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct GlobalQuoteParametersTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decode(_ fixture: String) throws -> GlobalQuote {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try GlobalQuoteRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test func entitlementIsOmittedByDefault() throws {
    #expect(try queryItems(GlobalQuoteRequest(symbol: "IBM").url) == ["function": "GLOBAL_QUOTE", "symbol": "IBM"])
  }

  @Test(arguments: Entitlement.allCases)
  func entitlementIsSent(entitlement: Entitlement) throws {
    let items = try queryItems(GlobalQuoteRequest(symbol: "300135.SHZ", entitlement: entitlement).url)
    #expect(items == ["function": "GLOBAL_QUOTE", "symbol": "300135.SHZ", "entitlement": entitlement.rawValue])
  }

  @Test func decodesCurrentIBMQuote() throws {
    let quote = try decode("GlobalQuoteIBM")
    #expect(quote.symbol == "IBM")
    #expect(quote.open == Decimal(string: "224.595"))
    #expect(quote.high == Decimal(string: "233"))
    #expect(quote.low == Decimal(string: "223.39"))
    #expect(quote.price == Decimal(string: "224.44"))
    #expect(quote.volume == 7835748)
    #expect(quote.previousClose == Decimal(string: "223.88"))
    #expect(quote.change == Decimal(string: "0.56"))
    #expect(quote.changePercent == 0.002501)
    #expect(quote.latestTradingDay == ISO8601DateFormatter().date(from: "2026-11-20T05:00:00Z"))
  }

  @Test func decodesShenzhenQuoteWithNegativeChange() throws {
    let quote = try decode("GlobalQuoteSHZ")
    #expect(quote.symbol == "300135.SHZ")
    #expect(quote.price == Decimal(string: "2.92"))
    #expect(quote.volume == 17091300)
    #expect(quote.change == Decimal(string: "-0.17"))
    #expect(quote.changePercent == -0.055016)
  }

  @Test func clientForwardsEntitlement() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GlobalQuoteIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let quote = try await api.globalQuote(symbol: "IBM", entitlement: .delayed)
    #expect(quote.price == Decimal(string: "224.44"))
    let items = queryItems(captured.withLock { $0 })
    #expect(items["entitlement"] == "delayed")
    #expect(items["apikey"] == "demo")
  }
}
