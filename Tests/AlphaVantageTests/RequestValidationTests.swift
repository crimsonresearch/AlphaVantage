//
//  RequestValidationTests.swift
//
//  Requests that take free text reject blank input before sending, and send it trimmed.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct RequestValidationTests {
  /// Builds a request from one string and returns its URL; each takes the string where the user would type it.
  static let requests: [(String, @Sendable (String) throws -> URL)] = [
    ("GLOBAL_QUOTE", { try GlobalQuoteRequest(symbol: $0).url }),
    ("TIME_SERIES_INTRADAY", { try TimeSeriesIntradayRequest(symbol: $0, interval: .fiveMinutes).url }),
    ("TIME_SERIES_DAILY", { try TimeSeriesDailyRequest(symbol: $0).url }),
    ("TIME_SERIES_DAILY_ADJUSTED", { try TimeSeriesDailyAdjustedRequest(symbol: $0).url }),
    ("TIME_SERIES_WEEKLY", { try TimeSeriesWeeklyRequest(symbol: $0).url }),
    ("TIME_SERIES_WEEKLY_ADJUSTED", { try TimeSeriesWeeklyAdjustedRequest(symbol: $0).url }),
    ("TIME_SERIES_MONTHLY", { try TimeSeriesMonthlyRequest(symbol: $0).url }),
    ("TIME_SERIES_MONTHLY_ADJUSTED", { try TimeSeriesMonthlyAdjustedRequest(symbol: $0).url }),
    ("OVERVIEW", { try CompanyOverviewRequest(symbol: $0).url }),
    ("COMPANY_LOGO", { try CompanyLogoRequest(symbol: $0).url }),
    ("ETF_PROFILE", { try ETFProfileRequest(symbol: $0).url }),
    ("DIVIDENDS", { try DividendsRequest(symbol: $0).url }),
    ("SPLITS", { try SplitsRequest(symbol: $0).url }),
    ("INCOME_STATEMENT", { try IncomeStatementRequest(symbol: $0).url }),
    ("BALANCE_SHEET", { try BalanceSheetRequest(symbol: $0).url }),
    ("CASH_FLOW", { try CashFlowRequest(symbol: $0).url }),
    ("SHARES_OUTSTANDING", { try SharesOutstandingRequest(symbol: $0).url }),
    ("EARNINGS", { try EarningsRequest(symbol: $0).url }),
    ("EARNINGS_ESTIMATES", { try EarningsEstimatesRequest(symbol: $0).url }),
    ("EARNINGS_CALENDAR", { try EarningsCalendarRequest(symbol: $0).url }),
    ("INSIDER_TRANSACTIONS", { try InsiderTransactionsRequest(symbol: $0).url }),
    ("INSTITUTIONAL_HOLDINGS", { try InstitutionalHoldingsRequest(symbol: $0).url }),
    ("REALTIME_PUT_CALL_RATIO", { try RealtimePutCallRatioRequest(symbol: $0).url }),
    ("REALTIME_VOLUME_OPEN_INTEREST_RATIO", { try RealtimeVolumeOpenInterestRatioRequest(symbol: $0).url }),
    ("SYMBOL_SEARCH", { try SymbolSearchRequest(query: $0).url }),
    ("CURRENCY_EXCHANGE_RATE from", { try CurrencyExchangeRateRequest(from: $0, to: "EUR").url }),
    ("CURRENCY_EXCHANGE_RATE to", { try CurrencyExchangeRateRequest(from: "BTC", to: $0).url }),
    ("FX_DAILY from", { try ForexTimeSeriesRequest(from: $0, to: "USD", period: .daily()).url }),
    ("FX_DAILY to", { try ForexTimeSeriesRequest(from: "EUR", to: $0, period: .daily()).url }),
    ("DIGITAL_CURRENCY_DAILY symbol", { try CryptoTimeSeriesRequest(symbol: $0, market: "EUR", period: .daily).url }),
    ("DIGITAL_CURRENCY_DAILY market", { try CryptoTimeSeriesRequest(symbol: "BTC", market: $0, period: .daily).url }),
  ]

  static let names = requests.map(\.0)

  private static func build(_ name: String, _ input: String) throws -> URL {
    let make = try #require(requests.first { $0.0 == name }?.1)
    return try make(input)
  }

  @Test(arguments: names)
  func blankInputIsRejected(name: String) {
    for blank in ["", " ", "\t\n"] {
      #expect(throws: AlphaVantageError.self) { try Self.build(name, blank) }
    }
  }

  @Test(arguments: names)
  func inputIsSentTrimmed(name: String) throws {
    let url = try Self.build(name, "  ABC \n")
    let values = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.compactMap(\.value) ?? []
    #expect(values.contains("ABC"))
    #expect(!values.contains { $0 != $0.trimmingCharacters(in: .whitespacesAndNewlines) })
  }

  @Test func errorNamesTheFunctionAndParameter() {
    do {
      _ = try ForexTimeSeriesRequest(from: "EUR", to: " ", period: .daily())
      Issue.record("Expected an error")
    } catch AlphaVantageError.invalid(let message) {
      #expect(message == "FX_DAILY to must not be empty")
    } catch {
      Issue.record("Unexpected error \(error)")
    }
  }

  @Test func earningsCalendarWithoutSymbolIsAllowed() throws {
    let items = try URLComponents(url: EarningsCalendarRequest().url, resolvingAgainstBaseURL: false)?.queryItems
    #expect(items == [URLQueryItem(name: "function", value: "EARNINGS_CALENDAR")])
  }
}
