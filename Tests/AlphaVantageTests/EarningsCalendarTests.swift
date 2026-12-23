//
//  EarningsCalendarTests.swift
//
//  EARNINGS_CALENDAR request, CSV decoding and client.
//  Fixtures:
//  - EarningsCalendar3Month: https://www.alphavantage.co/query?function=EARNINGS_CALENDAR&horizon=3month&apikey=demo
//    (fetched 2026-12-22), trimmed to the header, the first 10 rows and two more with a quoted name or a report time.
//  - EarningsCalendarIBM: https://www.alphavantage.co/query?function=EARNINGS_CALENDAR&symbol=IBM&horizon=12month&apikey=demo
//    (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct EarningsCalendarTests {
  private func decode(_ fixture: String) throws -> [UpcomingEarnings] {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "csv", subdirectory: "TestData")
    return try EarningsCalendarRequest().responseDataTransformer(data)
  }

  private func decode(row: String) throws -> [UpcomingEarnings] {
    let csv = "symbol,name,reportDate,fiscalDateEnding,estimate,currency,timeOfTheDay\r\n" + row + "\r\n"
    return try EarningsCalendarRequest().responseDataTransformer(Data(csv.utf8))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: EarningsCalendarRequest().url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "EARNINGS_CALENDAR")])
    let full = try URLComponents(url: EarningsCalendarRequest(symbol: "IBM", horizon: .twelveMonths).url,
                                 resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(full == [URLQueryItem(name: "function", value: "EARNINGS_CALENDAR"), URLQueryItem(name: "symbol", value: "IBM"),
                     URLQueryItem(name: "horizon", value: "12month")])
  }

  @Test func horizonValues() {
    #expect(EarningsCalendarHorizon.allCases.map(\.rawValue) == ["3month", "6month", "12month"])
  }

  @Test func decodesCalendar() throws {
    let calendar = try decode("EarningsCalendar3Month")
    #expect(calendar.count == 12)
    #expect(try calendar.first == UpcomingEarnings(symbol: "CTOR", name: "CITIUS ONCOLOGY INCORPORATED", reportDate: #require(MarketDay("2026-12-22")),
                                                   fiscalDateEnding: #require(MarketDay("2026-09-30")), estimate: nil, currency: "USD", reportTime: nil))
    let kbh = try #require(calendar.first { $0.symbol == "KBH" })
    #expect(kbh.estimate == Decimal(string: "1.19"))
    #expect(kbh.reportTime == .postMarket)
    #expect(calendar.first { $0.symbol == "PAYX" }?.reportTime == .preMarket)
    #expect(calendar.first { $0.symbol == "CTXR" }?.estimate == Decimal(string: "-0.41"))
    #expect(calendar.first { $0.symbol == "FLG" }?.name == "FLAGSTAR BANK, N.A.")
  }

  @Test func decodesSingleCompany() throws {
    #expect(try decode("EarningsCalendarIBM") == [UpcomingEarnings(
      symbol: "IBM", name: "INTERNATIONAL BUSINESS MACHINES CORPORATION", reportDate: #require(MarketDay("2027-01-27")),
      fiscalDateEnding: #require(MarketDay("2026-12-31")), estimate: Decimal(string: "4.63"), currency: "USD", reportTime: nil
    )])
  }

  @Test(arguments: ["X,x,2027-01-27,2026-12-31,4.63,USD,during-market", "X,x,2027-01-27,2026-12-31,4.63USD,USD,",
                    "X,x,,2026-12-31,4.63,USD,", "X,x,2027-01-27,2026-12-31,4.63,,"])
  func malformedRowsFail(row: String) {
    #expect(throws: DecodingError.self) { try decode(row: row) }
  }

  @Test func clientFetchesEarningsCalendar() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "EarningsCalendarIBM", extension: "csv", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let calendar = try await AlphaVantage.mocked(testIdentifier: identifier).earningsCalendar(symbol: "IBM", horizon: .twelveMonths)
    #expect(calendar.map(\.symbol) == ["IBM"])
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "EARNINGS_CALENDAR")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
    #expect(items.contains(URLQueryItem(name: "horizon", value: "12month")))
  }
}
