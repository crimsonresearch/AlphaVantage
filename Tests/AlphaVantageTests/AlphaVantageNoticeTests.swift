//
//  AlphaVantageNoticeTests.swift
//
//  Error, rate-limit and premium notices, which Alpha Vantage returns with HTTP 200, reach callers as
//  `AlphaVantageError` with the message instead of a generic decoding error.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Testing

struct AlphaVantageNoticeTests {
  // Real notice texts seen from the API.
  static let rateLimit = "Please query the demo URLs at no more than 2 requests per second."
  static let premium = "Thank you for using Alpha Vantage! This is a premium endpoint."
  static let invalidCall = "Invalid API call. Please retry or visit the documentation (https://www.alphavantage.co/documentation/) for TIME_SERIES_DAILY."

  private static func body(_ key: String, _ message: String) -> Data {
    // Encoding a [String: String] cannot fail; empty data would fail every test that uses it.
    (try? JSONEncoder().encode([key: message])) ?? Data()
  }

  // MARK: - Detection

  @Test func errorMessageMapsToErrorMessage() {
    guard case .errorMessage(let message)? = AlphaVantageNotice.error(in: Self.body("Error Message", Self.invalidCall)) else {
      Issue.record("Not detected as an error message")
      return
    }
    #expect(message == Self.invalidCall)
  }

  @Test(arguments: ["Information", "Note"])
  func informationAndNoteMapToInformation(key: String) {
    guard case .information(let message)? = AlphaVantageNotice.error(in: Self.body(key, Self.rateLimit)) else {
      Issue.record("\(key) not detected as information")
      return
    }
    #expect(message == Self.rateLimit)
  }

  @Test func errorMessageWinsWhenSeveralKeysArePresent() throws {
    let data = try JSONSerialization.data(withJSONObject: ["Information": "a", "Error Message": "b"])
    guard case .errorMessage("b")? = AlphaVantageNotice.error(in: data) else {
      Issue.record("Error Message should take precedence")
      return
    }
  }

  @Test(arguments: [
    #"{"Information": "x", "data": []}"#, // notice key alongside data
    #"{"Meta Data": {}, "Note": "x"}"#,
    #"{"Information": 1}"#, // not a string
    #"{}"#,
    #"[]"#,
    #""Information""#,
    #"not json"#,
    #"{"endpoint": "Realtime Bulk Quotes", "message": "This is a premium endpoint.", "data": []}"#,
  ])
  func otherBodiesAreNotNotices(json: String) {
    #expect(AlphaVantageNotice.error(in: Data(json.utf8)) == nil)
  }

  @Test func largeBodiesAreNotParsed() {
    let padded = String(repeating: " ", count: AlphaVantageNotice.maximumNoticeSize) + #"{"Information": "x"}"#
    #expect(AlphaVantageNotice.error(in: Data(padded.utf8)) == nil)
  }

  @Test(arguments: ["GlobalQuote", "TimeSeriesDaily", "SymbolSearch", "IndexCatalog", "RealtimeBulkQuotes",
                    "GlobalMarketStatusMixed", "TopGainersLosers", "IndexDataDJIWeekly", "SharesOutstandingMSFT"])
  func realFixturesAreNotNotices(fixture: String) throws {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    #expect(AlphaVantageNotice.error(in: data) == nil)
  }

  @Test func messageIsInTheErrorDescription() {
    #expect(AlphaVantageError.information(Self.rateLimit).localizedDescription.contains(Self.rateLimit))
    #expect(AlphaVantageError.errorMessage(Self.invalidCall).localizedDescription.contains(Self.invalidCall))
  }

  // MARK: - Client

  @Test func clientInstallsNoticeInterceptorFirst() {
    struct Passthrough: HTTPInterceptor {}
    let api = AlphaVantage(requestModifiers: [], interceptors: [Passthrough()])
    #expect(api.interceptors.count == 2)
    #expect(api.interceptors.first is AlphaVantageNoticeInterceptor)
    #expect(api.interceptors.last is Passthrough)
  }

  /// Every client method, so a notice from any endpoint is covered.
  private static let calls: [(String, @Sendable (AlphaVantage) async throws -> Void)] = [
    ("globalQuote", { _ = try await $0.globalQuote(symbol: "IBM") }),
    ("timeSeriesIntraday", { let _: TimeSeriesIntraday5Min = try await $0.timeSeriesIntraday(symbol: "IBM", interval: .fiveMinutes) }),
    ("timeSeriesDaily", { _ = try await $0.timeSeriesDaily(symbol: "IBM") }),
    ("timeSeriesDailyAdjusted", { _ = try await $0.timeSeriesDailyAdjusted(symbol: "IBM") }),
    ("timeSeriesWeekly", { _ = try await $0.timeSeriesWeekly(symbol: "IBM") }),
    ("timeSeriesWeeklyAdjusted", { _ = try await $0.timeSeriesWeeklyAdjusted(symbol: "IBM") }),
    ("timeSeriesMonthly", { _ = try await $0.timeSeriesMonthly(symbol: "IBM") }),
    ("timeSeriesMonthlyAdjusted", { _ = try await $0.timeSeriesMonthlyAdjusted(symbol: "IBM") }),
    ("realtimeBulkQuotes", { _ = try await $0.realtimeBulkQuotes(symbols: ["IBM"]) }),
    ("realtimeBulkBidAsk", { _ = try await $0.realtimeBulkBidAsk(symbols: ["IBM"]) }),
    ("symbolSearch", { _ = try await $0.symbolSearch(query: "IBM") }),
    ("globalMarketStatus", { _ = try await $0.globalMarketStatus() }),
    ("topGainersLosers", { _ = try await $0.topGainersLosers() }),
    ("indexData", { _ = try await $0.indexData(symbol: .dji, interval: .weekly) }),
    ("indexCatalog", { _ = try await $0.indexCatalog() }),
    ("realtimeOptions", { _ = try await $0.realtimeOptions(symbol: "IBM", requireGreeks: true) }),
    ("realtimePutCallRatio", { _ = try await $0.realtimePutCallRatio(symbol: "IBM") }),
    ("realtimeVolumeOpenInterestRatio", { _ = try await $0.realtimeVolumeOpenInterestRatio(symbol: "NVDA") }),
    ("historicalOptions", { _ = try await $0.historicalOptions(symbol: "IBM") }),
    ("historicalPutCallRatio", { _ = try await $0.historicalPutCallRatio(symbol: "IBM") }),
    ("historicalVolumeOpenInterestRatio", { _ = try await $0.historicalVolumeOpenInterestRatio(symbol: "NVDA") }),
    ("newsSentiment", { _ = try await $0.newsSentiment(tickers: ["AAPL"]) }),
    ("earningsCallTranscript", { _ = try await $0.earningsCallTranscript(symbol: "IBM", quarter: FiscalQuarter("2024Q1")!) }),
    ("insiderTransactions", { _ = try await $0.insiderTransactions(symbol: "IBM") }),
    ("congressTrades", { _ = try await $0.congressTrades(symbol: "AAPL") }),
    ("politicianMetadata", { _ = try await $0.politicianMetadata() }),
    ("institutionalHoldings", { _ = try await $0.institutionalHoldings(symbol: "IBM") }),
    ("analyticsFixedWindow", { _ = try await $0.analyticsFixedWindow(symbols: ["IBM"], range: .full, interval: .daily, calculations: [.mean]) }),
    ("analyticsSlidingWindow", { _ = try await $0.analyticsSlidingWindow(symbols: ["IBM"], range: .full, interval: .daily, windowSize: 20, calculations: [.mean]) }),
    ("companyOverview", { _ = try await $0.companyOverview(symbol: "IBM") }),
    ("companyLogo", { _ = try await $0.companyLogo(symbol: "IBM") }),
    ("etfProfile", { _ = try await $0.etfProfile(symbol: "QQQ") }),
    ("dividends", { _ = try await $0.dividends(symbol: "IBM") }),
    ("splits", { _ = try await $0.splits(symbol: "IBM") }),
    ("incomeStatement", { _ = try await $0.incomeStatement(symbol: "IBM") }),
    ("balanceSheet", { _ = try await $0.balanceSheet(symbol: "IBM") }),
    ("cashFlow", { _ = try await $0.cashFlow(symbol: "IBM") }),
    ("sharesOutstanding", { _ = try await $0.sharesOutstanding(symbol: "MSFT") }),
    ("earnings", { _ = try await $0.earnings(symbol: "IBM") }),
    ("earningsEstimates", { _ = try await $0.earningsEstimates(symbol: "IBM") }),
    ("listingStatus", { _ = try await $0.listingStatus() }),
    ("earningsCalendar", { _ = try await $0.earningsCalendar() }),
    ("ipoCalendar", { _ = try await $0.ipoCalendar() }),
    ("energyPrices", { _ = try await $0.energyPrices(.wti) }),
    ("commodityPrices", { _ = try await $0.commodityPrices(.copper) }),
    ("goldSilverSpot", { _ = try await $0.goldSilverSpot(.gold) }),
    ("goldSilverHistory", { _ = try await $0.goldSilverHistory(.silver, interval: .daily) }),
    ("realGDP", { _ = try await $0.realGDP() }),
    ("treasuryYield", { _ = try await $0.treasuryYield() }),
    ("federalFundsRate", { _ = try await $0.federalFundsRate() }),
    ("cpi", { _ = try await $0.cpi() }),
    ("economicIndicator", { _ = try await $0.economicIndicator(.inflation) }),
    ("currencyExchangeRate", { _ = try await $0.currencyExchangeRate(from: "BTC", to: "EUR") }),
    ("forexTimeSeries", { _ = try await $0.forexTimeSeries(from: "EUR", to: "USD", period: .daily()) }),
    ("cryptoTimeSeries", { _ = try await $0.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .daily) }),
    ("technicalIndicator", { _ = try await $0.technicalIndicator(.sma(timePeriod: 10, seriesType: .close), symbol: "IBM", interval: .daily) }),
  ]

  private func respond(_ body: Data, identifier: String) async throws {
    try await MockURLProtocol.setRequestHandler({ request in
      let url = try #require(request.url)
      return (body, HTTPURLResponse(url: url, statusCode: 200, headerFields: [.contentType(.json)]))
    }, forIdentifier: identifier)
  }

  @Test(arguments: calls.map(\.0))
  func everyEndpointSurfacesInformation(name: String) async throws {
    let call = try #require(Self.calls.first { $0.0 == name }?.1)
    let identifier = UUID().uuidString
    try await respond(Self.body("Information", Self.premium), identifier: identifier)
    do {
      try await call(.mocked(testIdentifier: identifier))
      Issue.record("\(name) returned data for a notice")
    } catch AlphaVantageError.information(let message) {
      #expect(message == Self.premium)
    } catch {
      Issue.record("\(name) threw \(error) instead of AlphaVantageError.information")
    }
  }

  @Test(arguments: calls.map(\.0))
  func everyEndpointSurfacesErrorMessage(name: String) async throws {
    let call = try #require(Self.calls.first { $0.0 == name }?.1)
    let identifier = UUID().uuidString
    try await respond(Self.body("Error Message", Self.invalidCall), identifier: identifier)
    do {
      try await call(.mocked(testIdentifier: identifier))
      Issue.record("\(name) returned data for an error")
    } catch AlphaVantageError.errorMessage(let message) {
      #expect(message == Self.invalidCall)
    } catch {
      Issue.record("\(name) threw \(error) instead of AlphaVantageError.errorMessage")
    }
  }

  @Test func noteFromClientIsInformation() async throws {
    let identifier = UUID().uuidString
    try await respond(Self.body("Note", Self.rateLimit), identifier: identifier)
    await #expect(throws: AlphaVantageError.self) {
      _ = try await AlphaVantage.mocked(testIdentifier: identifier).globalQuote(symbol: "IBM")
    }
  }
}
