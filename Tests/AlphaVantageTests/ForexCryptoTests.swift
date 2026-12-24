//
//  ForexCryptoTests.swift
//
//  CURRENCY_EXCHANGE_RATE, FX_* and CRYPTO_INTRADAY / DIGITAL_CURRENCY_*.
//  Fixtures: the documented demo URLs (apikey=demo, fetched 2026-12-23), series trimmed to the first 12 and last 3 bars:
//  CURRENCY_EXCHANGE_RATE&from_currency=BTC&to_currency=EUR, FX_INTRADAY&from_symbol=EUR&to_symbol=USD&interval=5min,
//  FX_DAILY|WEEKLY|MONTHLY&from_symbol=EUR&to_symbol=USD, CRYPTO_INTRADAY&symbol=ETH&market=USD&interval=5min,
//  DIGITAL_CURRENCY_DAILY|WEEKLY|MONTHLY&symbol=BTC&market=EUR.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct ForexCryptoTests {
  private static func fixture(_ name: String) throws -> Data {
    try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
  }

  private static func query(_ url: URL) -> String {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return items.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&")
  }

  private static func decimal(_ string: String) -> Decimal? {
    Decimal(string: string)
  }

  // MARK: - Exchange rate

  @Test func exchangeRateRequestMatchesDemoURL() throws {
    #expect(try Self.query(CurrencyExchangeRateRequest(from: "BTC", to: "EUR").url)
      == "function=CURRENCY_EXCHANGE_RATE&from_currency=BTC&to_currency=EUR")
  }

  @Test func decodesExchangeRate() throws {
    let rate = try CurrencyExchangeRateRequest(from: "BTC", to: "EUR").responseDataTransformer(Self.fixture("CurrencyExchangeRate"))
    #expect(rate.fromCode == "BTC")
    #expect(rate.fromName == "Bitcoin")
    #expect(rate.toCode == "EUR")
    #expect(rate.toName == "Euro")
    #expect(rate.rate == Self.decimal("43991.53"))
    #expect(rate.lastRefreshed.description == "2026-12-23 03:52:30")
    #expect(rate.timeZone.secondsFromGMT() == 0)
    #expect(rate.bidPrice == Self.decimal("43989.554"))
    #expect(rate.askPrice == Self.decimal("43993.505"))
    #expect(try JSONDecoder().decode(CurrencyExchangeRate.self, from: JSONEncoder().encode(rate)) == rate)
  }

  @Test func exchangeRateWithoutBidOrAsk() throws {
    let data = Data("""
    {"Realtime Currency Exchange Rate": {"1. From_Currency Code": "USD", "2. From_Currency Name": "United States Dollar",
    "3. To_Currency Code": "JPY", "4. To_Currency Name": "Japanese Yen", "5. Exchange Rate": "157.12",
    "6. Last Refreshed": "2026-12-23 03:52:30", "7. Time Zone": "UTC", "8. Bid Price": "-", "9. Ask Price": ""}}
    """.utf8)
    let rate = try CurrencyExchangeRate.decode(from: data)
    #expect(rate.rate == Self.decimal("157.12"))
    #expect(rate.bidPrice == nil)
    #expect(rate.askPrice == nil)
  }

  @Test(arguments: [
    ("5. Exchange Rate", "abc"), ("5. Exchange Rate", ""), ("7. Time Zone", "Nowhere/Here"), ("6. Last Refreshed", "today"),
    ("8. Bid Price", "1.2.3"), ("1. From_Currency Code", ""),
  ])
  func malformedExchangeRateFails(key: String, value: String) throws {
    var fields = try #require(JSONSerialization.jsonObject(with: Self.fixture("CurrencyExchangeRate")) as? [String: [String: String]])
    fields["Realtime Currency Exchange Rate"]?[key] = value
    #expect(throws: DecodingError.self) { try CurrencyExchangeRate.decode(from: JSONSerialization.data(withJSONObject: fields)) }
  }

  @Test func exchangeRateWithoutObjectFails() {
    #expect(throws: DecodingError.self) { try CurrencyExchangeRate.decode(from: Data("{}".utf8)) }
  }

  // MARK: - Forex series

  @Test(arguments: [
    (ForexPeriod.intraday(.fiveMinutes), "function=FX_INTRADAY&from_symbol=EUR&to_symbol=USD&interval=5min"),
    (.intraday(.oneHour, outputSize: .full), "function=FX_INTRADAY&from_symbol=EUR&to_symbol=USD&interval=60min&outputsize=full"),
    (.daily(), "function=FX_DAILY&from_symbol=EUR&to_symbol=USD"),
    (.daily(outputSize: .compact), "function=FX_DAILY&from_symbol=EUR&to_symbol=USD&outputsize=compact"),
    (.weekly, "function=FX_WEEKLY&from_symbol=EUR&to_symbol=USD"),
    (.monthly, "function=FX_MONTHLY&from_symbol=EUR&to_symbol=USD"),
  ])
  func forexRequestQuery(period: ForexPeriod, expected: String) throws {
    #expect(try Self.query(ForexTimeSeriesRequest(from: "EUR", to: "USD", period: period).url) == expected)
  }

  @Test(arguments: [
    ("ForexIntraday", ForexPeriod.intraday(.fiveMinutes), "2026-12-23 03:55:00", ["1.068800", "1.069000", "1.068800", "1.068900"],
     "2026-12-22 19:40:00", IntradayInterval.fiveMinutes as IntradayInterval?, OutputSize.compact as OutputSize?),
    ("ForexDaily", .daily(), "2026-12-22", ["1.06990", "1.07190", "1.06730", "1.06980"], "2026-08-05", nil, .compact),
    ("ForexWeekly", .weekly, "2026-12-22", ["1.06700", "1.07190", "1.06650", "1.06980"], "2007-11-02", nil, nil),
    ("ForexMonthly", .monthly, "2026-12-22", ["1.08810", "1.09250", "1.06620", "1.06980"], "2007-11-30", nil, nil),
  ])
  func decodesForexFixture(fixture: String, period: ForexPeriod, first: String, ohlc: [String], last: String,
                           interval: IntradayInterval?, outputSize: OutputSize?) throws
  {
    let series = try ForexTimeSeriesRequest(from: "EUR", to: "USD", period: period).responseDataTransformer(Self.fixture(fixture))
    #expect(series.fromSymbol == "EUR")
    #expect(series.toSymbol == "USD")
    #expect(series.interval == interval)
    #expect(series.outputSize == outputSize)
    #expect(series.timeZone.secondsFromGMT() == 0)
    #expect(series.lastRefreshed.day == MarketTimestamp(first)?.day)
    #expect(series.bars.count == 15)
    let bar = try #require(series.bars.first)
    #expect(bar.timestamp.description == first)
    #expect([bar.open, bar.high, bar.low, bar.close] == ohlc.compactMap(Self.decimal))
    #expect(series.bars.last?.timestamp.description == last)
    #expect(series.bars.map(\.timestamp) == series.bars.map(\.timestamp).sorted(by: >))
    #expect(try JSONDecoder().decode(ForexTimeSeries.self, from: JSONEncoder().encode(series)) == series)
  }

  // MARK: - Crypto series

  @Test(arguments: [
    (CryptoPeriod.intraday(.fiveMinutes), "function=CRYPTO_INTRADAY&symbol=ETH&market=USD&interval=5min"),
    (.intraday(.oneMinute, outputSize: .full), "function=CRYPTO_INTRADAY&symbol=ETH&market=USD&interval=1min&outputsize=full"),
    (.daily, "function=DIGITAL_CURRENCY_DAILY&symbol=ETH&market=USD"),
    (.weekly, "function=DIGITAL_CURRENCY_WEEKLY&symbol=ETH&market=USD"),
    (.monthly, "function=DIGITAL_CURRENCY_MONTHLY&symbol=ETH&market=USD"),
  ])
  func cryptoRequestQuery(period: CryptoPeriod, expected: String) throws {
    #expect(try Self.query(CryptoTimeSeriesRequest(symbol: "ETH", market: "USD", period: period).url) == expected)
  }

  @Test func decodesCryptoIntradayWithNumericVolume() throws {
    let series = try CryptoTimeSeriesRequest(symbol: "ETH", market: "USD", period: .intraday(.fiveMinutes))
      .responseDataTransformer(Self.fixture("CryptoIntraday"))
    #expect(series.symbol == "ETH")
    #expect(series.name == "Ethereum")
    #expect(series.market == "USD")
    #expect(series.marketName == "United States Dollar")
    #expect(series.interval == .fiveMinutes)
    #expect(series.outputSize == .compact)
    #expect(series.bars.count == 15)
    let bar = try #require(series.bars.first)
    #expect(bar.timestamp.description == "2026-12-23 03:45:00")
    #expect(bar.open == Self.decimal("1515.11"))
    #expect(bar.close == Self.decimal("1518.84"))
    #expect(bar.volume == 362)
  }

  @Test(arguments: [
    ("DigitalCurrencyDaily", CryptoPeriod.daily, "Daily", "24.48363635", "2026-01-08", 15),
    ("DigitalCurrencyWeekly", .weekly, "Weekly", "802.99912336", "2026-01-18", 15),
    ("DigitalCurrencyMonthly", .monthly, "Monthly", "15265.88621527", "2026-02-28", 11),
  ])
  func decodesDigitalCurrencyFixture(fixture: String, period: CryptoPeriod, word: String, volume: String, last: String,
                                     count: Int) throws
  {
    let series = try CryptoTimeSeriesRequest(symbol: "BTC", market: "EUR", period: period)
      .responseDataTransformer(Self.fixture(fixture))
    #expect(series.information == "\(word) Prices and Volumes for Digital Currency")
    #expect(series.symbol == "BTC")
    #expect(series.market == "EUR")
    #expect(series.marketName == "Euro")
    #expect(series.interval == nil)
    #expect(series.outputSize == nil)
    #expect(series.lastRefreshed.description == "2026-12-23 00:00:00")
    #expect(series.bars.count == count)
    #expect(series.bars.first?.timestamp.description == "2026-12-23")
    #expect(series.bars.first?.close == Self.decimal("44052.3"))
    #expect(series.bars.first?.volume == Self.decimal(volume))
    #expect(series.bars.last?.timestamp.description == last)
    #expect(try JSONDecoder().decode(CryptoTimeSeries.self, from: JSONEncoder().encode(series)) == series)
  }

  // MARK: - Malformed series

  private static func forexBody(meta: [String: String]? = nil, key: String = "Time Series FX (Daily)",
                                bars: [String: [String: String]] = ["2026-12-22": ["1. open": "1", "2. high": "2", "3. low": "0.5",
                                                                                   "4. close": "1.5"]]) throws -> Data
  {
    let meta = meta ?? ["1. Information": "Forex Daily", "2. From Symbol": "EUR", "3. To Symbol": "USD",
                        "4. Output Size": "Compact", "5. Last Refreshed": "2026-12-22", "6. Time Zone": "UTC"]
    return try JSONSerialization.data(withJSONObject: ["Meta Data": meta, key: bars])
  }

  @Test func wellFormedForexBodyDecodes() throws {
    let series = try ForexTimeSeries.decode(from: Self.forexBody())
    #expect(series.bars.first?.close == Self.decimal("1.5"))
  }

  @Test(arguments: [
    ["1. open": "1", "2. high": "2", "3. low": "0.5"],
    ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5", "5. volume": "3"],
    ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "x"],
    ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": ""],
    ["open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5"],
  ])
  func malformedForexBarFails(bar: [String: String]) throws {
    let data = try Self.forexBody(bars: ["2026-12-22": bar])
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: data) }
  }

  @Test(arguments: ["2026-02-30", "2026-12-22T00:00", "yesterday"])
  func malformedForexTimestampFails(timestamp: String) throws {
    let data = try Self.forexBody(bars: [timestamp: ["1. open": "1", "2. high": "2", "3. low": "0.5", "4. close": "1.5"]])
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: data) }
  }

  @Test(arguments: ["2. From Symbol", "3. To Symbol", "5. Last Refreshed", "6. Time Zone", "1. Information"])
  func missingForexMetadataFails(key: String) {
    var meta = ["1. Information": "Forex Daily", "2. From Symbol": "EUR", "3. To Symbol": "USD", "5. Last Refreshed": "2026-12-22",
                "6. Time Zone": "UTC"]
    meta[key] = nil
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: Self.forexBody(meta: meta)) }
  }

  @Test(arguments: [("4. Output Size", "Huge"), ("5. Interval", "2min"), ("6. Time Zone", "Mars/Olympus")])
  func unknownForexMetadataValueFails(key: String, value: String) {
    var meta = ["1. Information": "Forex Daily", "2. From Symbol": "EUR", "3. To Symbol": "USD", "5. Last Refreshed": "2026-12-22",
                "6. Time Zone": "UTC"]
    meta[key] = value
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: Self.forexBody(meta: meta)) }
  }

  @Test func forexWithoutOrWithTwoSeriesFails() throws {
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: Self.forexBody(key: "Time Series (Daily)")) }
    var object = try #require(JSONSerialization.jsonObject(with: Self.forexBody()) as? [String: Any])
    object["Time Series FX (Weekly)"] = [String: Any]()
    #expect(throws: DecodingError.self) { try ForexTimeSeries.decode(from: JSONSerialization.data(withJSONObject: object)) }
  }

  @Test func cryptoBarWithoutVolumeFails() throws {
    var object = try #require(JSONSerialization.jsonObject(with: Self.fixture("DigitalCurrencyMonthly")) as? [String: Any])
    var series = try #require(object["Time Series (Digital Currency Monthly)"] as? [String: [String: String]])
    series["2026-12-23"]?["5. volume"] = nil
    object["Time Series (Digital Currency Monthly)"] = series
    #expect(throws: DecodingError.self) { try CryptoTimeSeries.decode(from: JSONSerialization.data(withJSONObject: object)) }
  }

  // MARK: - Client

  @Test func clientFetchesForexCryptoAndExchangeRate() async throws {
    let urls = Mutex<[URL]>([])
    for (fixture, call) in [
      ("CurrencyExchangeRate", { @Sendable (api: AlphaVantage) in _ = try await api.currencyExchangeRate(from: "BTC", to: "EUR") }),
      ("ForexWeekly", { @Sendable in _ = try await $0.forexTimeSeries(from: "EUR", to: "USD", period: .weekly) }),
      ("DigitalCurrencyDaily", { @Sendable in _ = try await $0.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .daily) }),
    ] as [(String, @Sendable (AlphaVantage) async throws -> Void)] {
      let identifier = UUID().uuidString
      try await MockURLProtocol.respond(withFixture: fixture, forIdentifier: identifier) { request in
        if let url = request.url { urls.withLock { $0.append(url) } }
      }
      try await call(AlphaVantage.mocked(testIdentifier: identifier))
    }
    #expect(urls.withLock { $0 }.map(Self.query) == [
      "function=CURRENCY_EXCHANGE_RATE&from_currency=BTC&to_currency=EUR&apikey=demo",
      "function=FX_WEEKLY&from_symbol=EUR&to_symbol=USD&apikey=demo",
      "function=DIGITAL_CURRENCY_DAILY&symbol=BTC&market=EUR&apikey=demo",
    ])
  }
}
