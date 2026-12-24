//
//  ReadmeExamplesTests.swift
//
//  The README's examples, compiled so they can't drift from the API. They are built, not run.
//

import AlphaVantage
import Foundation
import Testing

struct ReadmeExamplesTests {
  private struct Keychain {
    func alphaVantageKey() async throws -> String {
      "demo"
    }
  }

  /// Never called: compiling it is the test.
  private func examples(keychain: Keychain) async throws {
    let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "YOUR_KEY")])
    let quote = try await api.globalQuote(symbol: "IBM")
    print(quote.price, quote.changePercent)

    _ = AlphaVantage(requestModifiers: [APIKeyModifier { try await keychain.alphaVantageKey() }])

    let daily = try await api.timeSeriesDaily(symbol: "IBM", outputSize: .full)
    for bar in daily.bars.prefix(5) {
      print(bar.timestamp, bar.close, bar.volume)
    }
    let intraday = try await api.timeSeriesIntraday(symbol: "IBM", interval: .fiveMinutes)
    let _: Date? = intraday.bars.first?.timestamp.date(in: intraday.timeZone)

    _ = try await api.companyOverview(symbol: "IBM")
    _ = try await api.incomeStatement(symbol: "IBM")
    _ = try await api.earningsCalendar(horizon: .threeMonths)

    let sma = try await api.technicalIndicator(.sma(timePeriod: 20, seriesType: .close), symbol: "IBM", interval: .daily)
    let macd = try await api.technicalIndicator(.macd(seriesType: .close), symbol: "IBM", interval: .daily)
    let _: Decimal? = sma.values.first?.value
    let _: Decimal? = macd.values.first?["MACD_Signal"]

    _ = try await api.currencyExchangeRate(from: "USD", to: "JPY")
    _ = try await api.forexTimeSeries(from: "EUR", to: "USD", period: .daily())
    _ = try await api.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .weekly)
    _ = try await api.energyPrices(.wti, interval: .monthly)

    _ = try await api.realGDP(interval: .quarterly)
    _ = try await api.newsSentiment(tickers: ["AAPL"], limit: 50)
    _ = try await api.topGainersLosers()

    do {
      _ = try await api.globalQuote(symbol: "IBM")
    } catch AlphaVantageError.information(let message) {
      print(message)
    }
  }

  @Test func examplesCompile() {
    _ = examples
  }
}
