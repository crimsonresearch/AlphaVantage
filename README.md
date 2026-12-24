# AlphaVantage

A Swift client for the [Alpha Vantage](https://www.alphavantage.co/documentation/) market data API. It covers all
128 API functions: stock quotes and time series, options, fundamentals, news and other Alpha Intelligence data, forex,
crypto, commodities, economic indicators and the 53 technical indicators.

- **Typed results.** Every endpoint returns a `Sendable`, `Codable` model, never a dictionary of strings.
- **Strict decoding.** A value that isn't a valid number, date or timestamp fails to decode instead of quietly
  becoming `0` or a guess. Money is `Decimal`; percentages and scores are `Double`.
- **Errors you can act on.** Alpha Vantage answers errors and rate limits with HTTP 200 and a message; these become
  `AlphaVantageError` values.
- **Safe API key handling.** The key is only sent to `www.alphavantage.co`, never logged, and can be fetched per
  request.

## Requirements

- Swift 6.3 or later (Xcode 26.4 or later)
- iOS 18, macOS 15, tvOS 18, watchOS 11, Mac Catalyst 18 or visionOS 2

## Installation

Add the package to `Package.swift`:

```swift
dependencies: [
  .package(url: "https://github.com/crimsonresearch/AlphaVantage.git", from: "0.1.0"),
],
targets: [
  .target(name: "MyApp", dependencies: ["AlphaVantage"]),
]
```

or in Xcode choose **File › Add Package Dependencies…** and enter the repository URL.

## Getting started

Get a free key from [alphavantage.co](https://www.alphavantage.co/support/#api-key), then create a client:

```swift
import AlphaVantage

let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "YOUR_KEY")])

let quote = try await api.globalQuote(symbol: "IBM")
print(quote.price, quote.changePercent)
```

### Supplying the key per request

If the key isn't known when the client is created, or can change (a key in the Keychain, rotation, a key per user),
give the modifier a closure or an `APIKeyProvider`. It is called for each request:

```swift
let api = AlphaVantage(requestModifiers: [APIKeyModifier { try await keychain.alphaVantageKey() }])
```

The key is only added to requests for `www.alphavantage.co` (pass `allowedHosts:` to use a proxy), an empty key fails
the request instead of sending it, and printing or dumping the modifier shows `<redacted>`.

## Documentation

The package includes a DocC catalog with articles on getting started, managing the API key, errors and dates.
In Xcode choose **Product › Build Documentation**.

## Examples

### Stock time series

Intraday, daily, weekly and monthly series all return `StockTimeSeries`; the adjusted variants return
`AdjustedStockTimeSeries`. Bars are sorted latest first.

```swift
let daily = try await api.timeSeriesDaily(symbol: "IBM", outputSize: .full)
for bar in daily.bars.prefix(5) {
  print(bar.timestamp, bar.close, bar.volume)
}

let intraday = try await api.timeSeriesIntraday(symbol: "IBM", interval: .fiveMinutes)
let latest = intraday.bars.first?.timestamp.date(in: intraday.timeZone) // a Date
```

Timestamps are `MarketTimestamp` values: a day, or a day and time, exactly as Alpha Vantage wrote it, in the series'
`timeZone`. `date(in:)` turns one into a `Date`. Days without a time, such as dividend or earnings dates, are
`MarketDay`.

### Fundamentals and calendars

```swift
let overview = try await api.companyOverview(symbol: "IBM")
let income = try await api.incomeStatement(symbol: "IBM")
let upcoming = try await api.earningsCalendar(horizon: .threeMonths)
```

### Technical indicators

One method covers all 53 indicators. Each `TechnicalIndicator` case takes that indicator's parameters; optional ones
default to Alpha Vantage's own defaults.

```swift
let sma = try await api.technicalIndicator(.sma(timePeriod: 20, seriesType: .close), symbol: "IBM", interval: .daily)
let macd = try await api.technicalIndicator(.macd(seriesType: .close), symbol: "IBM", interval: .daily)
let latestSMA = sma.values.first?.value        // Decimal?
let signal = macd.values.first?["MACD_Signal"] // Decimal?
```

### Forex, crypto and commodities

```swift
let rate = try await api.currencyExchangeRate(from: "USD", to: "JPY")
let eurusd = try await api.forexTimeSeries(from: "EUR", to: "USD", period: .daily())
let bitcoin = try await api.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .weekly)
let oil = try await api.energyPrices(.wti, interval: .monthly)
```

### Economic indicators, news and more

```swift
let gdp = try await api.realGDP(interval: .quarterly)
let news = try await api.newsSentiment(tickers: ["AAPL"], limit: 50)
let movers = try await api.topGainersLosers()
```

Every endpoint also has a request type (`GlobalQuoteRequest`, `TechnicalIndicatorRequest` and so on) if you want to
build and send requests yourself.

## Errors

Client methods throw:

| Error | When |
| --- | --- |
| `AlphaVantageError.invalid(_:)` | A parameter is invalid, such as an empty symbol, before anything is sent. |
| `AlphaVantageError.errorMessage(_:)` | Alpha Vantage rejected the call, for example an unknown symbol. |
| `AlphaVantageError.information(_:)` | A rate-limit or premium-endpoint notice. |
| `DecodingError` | The response didn't have the expected shape or values. |
| `URLError` | Network failures, or a missing API key. |

```swift
do {
  let quote = try await api.globalQuote(symbol: "IBM")
} catch AlphaVantageError.information(let message) {
  // Rate limited, or the endpoint needs a premium key.
}
```

The free key allows a limited number of requests per day. Endpoints marked "premium" in their documentation, such as
realtime options or intraday forex, need a paid key.

## Caching

Every model encodes to JSON and decodes back unchanged, so results can be stored with `JSONEncoder` and read later
with `JSONDecoder`.

## Development

```sh
swift build
swift test
swiftformat Sources Tests --lint
swiftlint lint --strict
```

Tests run against recorded responses in `Tests/AlphaVantageTests/TestData`, fetched with Alpha Vantage's public demo
key, so they need no network access or key.

## License

See [LICENSE](LICENSE).
