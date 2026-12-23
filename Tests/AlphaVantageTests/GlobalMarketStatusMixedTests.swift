//
//  GlobalMarketStatusMixedTests.swift
//
//  The MARKET_STATUS request, and a response with both open and closed markets.
//  Fixture: https://www.alphavantage.co/query?function=MARKET_STATUS&apikey=demo (2026-11-22, Asian session).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct GlobalMarketStatusMixedTests {
  private func decode() throws -> GlobalMarketStatus {
    let data = try Bundle.module.mockData(forResource: "GlobalMarketStatusMixed", withExtension: "json", subdirectory: "TestData")
    return try GlobalMarketStatusRequest().responseDataTransformer(data)
  }

  @Test func requestSendsOnlyFunction() throws {
    let url = try GlobalMarketStatusRequest().url
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "MARKET_STATUS")])
  }

  @Test func decodesAllMarkets() throws {
    let status = try decode()
    #expect(status.endpoint == "Global Market Open & Close Status")
    #expect(status.markets.count == 16)
    #expect(status.markets.filter { $0.marketType == .equity }.count == 14)
    #expect(Set(status.markets.map(\.marketType)) == Set(GlobalMarketStatus.Market.MarketType.allCases))
  }

  @Test func decodesOpenAndClosedMarkets() throws {
    let markets = try decode().markets
    let open = Set(markets.filter(\.isOpen).map(\.region))
    #expect(open == ["Japan", "India", "Mainland China", "Hong Kong", "Global"])
    // Six open: four equity venues plus forex and crypto, which share the region "Global".
    #expect(markets.filter(\.isOpen).count == 6)
    #expect(markets.filter { $0.currentStatus == .closed }.count == 10)
  }

  @Test func decodesMarketDetails() throws {
    let markets = try decode().markets
    let us = try #require(markets.first { $0.region == "United States" })
    #expect(us.primaryExchanges == "NASDAQ, NYSE, AMEX, BATS")
    #expect(us.localOpen == "09:30")
    #expect(us.localClose == "16:15")
    #expect(us.currentStatus == .closed)
    #expect(!us.isOpen)
    #expect(us.notes.isEmpty)

    let japan = try #require(markets.first { $0.region == "Japan" })
    #expect(japan.notes == "Noon trading break from 11:30 to 12:30 local time")
  }

  private func marketJSON(type: String = "Equity", status: String = "open") -> Data {
    Data("""
    {"market_type": "\(type)", "region": "X", "primary_exchanges": "X", "local_open": "09:30",
     "local_close": "16:00", "current_status": "\(status)", "notes": ""}
    """.utf8)
  }

  @Test(arguments: GlobalMarketStatus.Market.MarketType.allCases)
  func decodesEveryMarketType(type: GlobalMarketStatus.Market.MarketType) throws {
    let market = try JSONDecoder().decode(GlobalMarketStatus.Market.self, from: marketJSON(type: type.rawValue))
    #expect(market.marketType == type)
  }

  @Test(arguments: [("open", true), ("closed", false)])
  func decodesStatus(raw: String, isOpen: Bool) throws {
    let market = try JSONDecoder().decode(GlobalMarketStatus.Market.self, from: marketJSON(status: raw))
    #expect(market.isOpen == isOpen)
    #expect(market.currentStatus.rawValue == raw)
  }

  @Test(arguments: [("Commodity", "open"), ("equity", "open"), ("Equity", "Open"), ("Equity", "halted"), ("Equity", "")])
  func unknownValuesFailDecoding(type: String, status: String) {
    #expect(throws: DecodingError.self) {
      try JSONDecoder().decode(GlobalMarketStatus.Market.self, from: marketJSON(type: type, status: status))
    }
  }

  @Test func encodesBackToAlphaVantageStrings() throws {
    let market = try JSONDecoder().decode(GlobalMarketStatus.Market.self, from: marketJSON(type: "Cryptocurrency", status: "closed"))
    let json = try #require(String(data: JSONEncoder().encode(market), encoding: .utf8))
    #expect(json.contains(#""market_type":"Cryptocurrency""#))
    #expect(json.contains(#""current_status":"closed""#))
  }

  @Test func clientReturnsMarkets() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "GlobalMarketStatusMixed", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let markets = try await api.globalMarketStatus()
    #expect(markets.count == 16)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(Set(items.map(\.name)) == ["function", "apikey"])
  }
}
