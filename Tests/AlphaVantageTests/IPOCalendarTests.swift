//
//  IPOCalendarTests.swift
//
//  IPO_CALENDAR request, CSV decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=IPO_CALENDAR&apikey=demo (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct IPOCalendarTests {
  private static let header = "symbol,name,ipoDate,priceRangeLow,priceRangeHigh,currency,exchange\r\n"

  private func decode(_ csv: String) throws -> [UpcomingIPO] {
    try IPOCalendarRequest().responseDataTransformer(Data(csv.utf8))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: IPOCalendarRequest().url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "IPO_CALENDAR")])
  }

  @Test func decodesFixture() throws {
    let data = try Bundle.module.mockData(forResource: "IPOCalendar", withExtension: "csv", subdirectory: "TestData")
    let ipos = try IPOCalendarRequest().responseDataTransformer(data)
    #expect(ipos.map(\.symbol) == ["SPYB", "SPYP", "POLS"])
    #expect(try ipos.first == UpcomingIPO(symbol: "SPYB", name: "Tradr 2X Long SPY Weekly ETF", ipoDate: #require(MarketDay("2026-12-23")),
                                          priceRangeLow: 0, priceRangeHigh: 0, currency: "USD", exchange: "NYSE"))
  }

  @Test func decodesPriceRange() throws {
    let ipos = try decode(Self.header + "NEWC,\"New Co, Inc.\",2027-01-15,14.5,16,USD,NASDAQ\r\nETF1,Fund,2027-01-16,,,USD,NYSE\r\n")
    #expect(ipos[0].name == "New Co, Inc.")
    #expect(ipos[0].priceRangeLow == Decimal(string: "14.5"))
    #expect(ipos[0].priceRangeHigh == 16)
    #expect(ipos[1].priceRangeLow == nil)
    #expect(ipos[1].priceRangeHigh == nil)
  }

  @Test func noIPOsIsAnEmptyList() throws {
    #expect(try decode(Self.header).isEmpty)
  }

  @Test(arguments: ["X,x,2027-01-15,$14,16,USD,NYSE", "X,x,soon,14,16,USD,NYSE", "X,x,2027-01-15,14,16,USD,"])
  func malformedRowsFail(row: String) {
    #expect(throws: DecodingError.self) { try decode(Self.header + row + "\r\n") }
  }

  @Test func garbledNoticeThrowsInformation() {
    #expect {
      try decode(Self.header + "I,n,f,o,r,m,a\r\n")
    } throws: { error in
      if case AlphaVantageError.information = error { true } else { false }
    }
  }

  @Test func clientFetchesIPOCalendar() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "IPOCalendar", extension: "csv", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let ipos = try await AlphaVantage.mocked(testIdentifier: identifier).ipoCalendar()
    #expect(ipos.count == 3)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "IPO_CALENDAR")))
  }
}
