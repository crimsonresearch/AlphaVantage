//
//  RoundTripTests.swift
//
//  Every model decodes what it encodes, so results can be cached as JSON and read back unchanged.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct RoundTripTests {
  /// Decodes `fixture` with `request`, encodes the result, decodes that, and returns whether the two are equal.
  private static func roundTrips<R: HTTPRequestConfigurable>(_ request: R, _ fixture: String, extension ext: String = "json") throws
    -> Bool where R.ResultType: Codable & Equatable
  {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: ext, subdirectory: "TestData")
    let value = try request.responseDataTransformer(data)
    return try JSONDecoder().decode(R.ResultType.self, from: JSONEncoder().encode(value)) == value
  }

  static let cases: [(String, @Sendable () throws -> Bool)] = [
    ("GlobalQuote", { try roundTrips(GlobalQuoteRequest(symbol: "IBM"), "GlobalQuoteIBM") }),
    ("TopGainersLosers", { try roundTrips(TopGainersLosersRequest(), "TopGainersLosers") }),
    ("SymbolSearch", { try roundTrips(SymbolSearchRequest(query: "BA"), "SymbolSearchBA") }),
    ("GlobalMarketStatus", { try roundTrips(GlobalMarketStatusRequest(), "GlobalMarketStatus") }),
    ("RealtimeBulkBidAsk", { try roundTrips(RealtimeBulkBidAskRequest(symbols: ["IBM"]), "RealtimeBulkBidAsk") }),
    ("RealtimeBulkQuotes", { try roundTrips(RealtimeBulkQuotesRequest(symbols: ["IBM"]), "RealtimeBulkQuotes") }),
    ("IndexData", { try roundTrips(IndexDataRequest(symbol: .spx, interval: .weekly), "IndexDataSPXWeekly") }),
    ("IndexCatalog", { try roundTrips(IndexCatalogRequest(), "IndexCatalog") }),
    ("ETFProfile", { try roundTrips(ETFProfileRequest(symbol: "QQQ"), "ETFProfileQQQ") }),
    ("CompanyLogo", { try roundTrips(CompanyLogoRequest(symbol: "IBM"), "CompanyLogoIBM") }),
    ("IncomeStatement", { try roundTrips(IncomeStatementRequest(symbol: "IBM"), "IncomeStatementIBM") }),
    ("BalanceSheet", { try roundTrips(BalanceSheetRequest(symbol: "IBM"), "BalanceSheetIBM") }),
    ("CashFlow", { try roundTrips(CashFlowRequest(symbol: "IBM"), "CashFlowIBM") }),
    ("InstitutionalHoldings", { try roundTrips(InstitutionalHoldingsRequest(symbol: "IBM"), "InstitutionalHoldingsIBM") }),
    ("ListingStatus", { try roundTrips(ListingStatusRequest(), "ListingStatusActive", extension: "csv") }),
    ("EarningsCalendar", { try roundTrips(EarningsCalendarRequest(), "EarningsCalendar3Month", extension: "csv") }),
    ("IPOCalendar", { try roundTrips(IPOCalendarRequest(), "IPOCalendar", extension: "csv") }),
    ("GoldSilverSpot", { try roundTrips(GoldSilverSpotRequest(metal: .silver), "GoldSilverSpotSilver") }),
    ("VolumeOpenInterestRatio", { try roundTrips(RealtimeVolumeOpenInterestRatioRequest(symbol: "IBM"), "RealtimeVolumeOpenInterestRatio") }),
    ("HistoricalOptions", { try roundTrips(HistoricalOptionsRequest(symbol: "IBM"), "HistoricalOptionsLatest") }),
  ]

  @Test(arguments: cases.map(\.0))
  func modelRoundTrips(name: String) throws {
    let check = try #require(Self.cases.first { $0.0 == name }?.1)
    #expect(try check())
  }
}
