# Getting Started

Add the package, create a client and make your first request.

## Overview

You need a free API key from [alphavantage.co](https://www.alphavantage.co/support/#api-key) and Swift 6.3 or later.

### Add the package

Add AlphaVantage to `Package.swift`:

```swift
dependencies: [
  .package(url: "https://github.com/crimsonresearch/AlphaVantage.git", from: "0.1.0"),
],
targets: [
  .target(name: "MyApp", dependencies: ["AlphaVantage"]),
]
```

or in Xcode choose **File › Add Package Dependencies…** and enter the repository URL.

### Create a client

Create one ``AlphaVantage/AlphaVantage`` and reuse it. Its ``APIKeyModifier`` adds your key to every request:

```swift
import AlphaVantage

let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "YOUR_KEY")])
```

To read the key from the Keychain or change it at run time, see <doc:ManagingTheAPIKey>.

### Make a request

Each Alpha Vantage function has an `async` method that returns a typed model:

```swift
let quote = try await api.globalQuote(symbol: "IBM")
print(quote.price, quote.changePercent)

let daily = try await api.timeSeriesDaily(symbol: "IBM", outputSize: .full)
for bar in daily.bars.prefix(5) {
  print(bar.timestamp, bar.close, bar.volume)
}
```

Time series bars are sorted latest first. Their timestamps are ``MarketTimestamp`` values in the series' time zone;
see <doc:DatesAndTimes>.

### Use the technical indicators

One method covers all 53 indicators. Each ``TechnicalIndicator`` case takes that indicator's parameters, and optional
ones default to Alpha Vantage's own defaults:

```swift
let sma = try await api.technicalIndicator(.sma(timePeriod: 20, seriesType: .close), symbol: "IBM", interval: .daily)
let latest = sma.values.first?.value // Decimal?
```

### Send requests yourself

Every function also has a request type, such as ``GlobalQuoteRequest`` or ``TechnicalIndicatorRequest``. Build one
when you want to send it through your own HTTP pipeline; its `responseDataTransformer` decodes the response.

### Cache results

Every model encodes to JSON and decodes back unchanged, so you can store results with `JSONEncoder` and read them
later with `JSONDecoder`.
