# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- Alpha Vantage's error, rate-limit and premium notices (`{"Error Message": ...}`, `{"Information": ...}`, `{"Note": ...}`, sent with HTTP 200) now throw `AlphaVantageError.errorMessage` or `.information` carrying the message, from every client method. Previously they surfaced as a generic `DecodingError`. This is done by `AlphaVantageNoticeInterceptor`, which `AlphaVantage` always installs first.
- `AlphaVantage.init(session:requestModifiers:interceptors:)` accepts additional response interceptors, applied after the notice interceptor.
- `TimeSeriesIntradayRequest` and `timeSeriesIntraday` accept the optional `adjusted`, `extendedHours`, `month`, `outputSize` and `entitlement` parameters. Parameters left `nil` are not sent. Existing calls are unchanged.
- `REALTIME_OPTIONS` (premium): `RealtimeOptionsRequest`, `realtimeOptions(symbol:requireGreeks:contract:expiration:)`, the `OptionContract` model and `OptionType` (`.call`, `.put`). Prices are `Decimal`; implied volatility and greeks are optional `Double`s, present with `requireGreeks: true`.
- `REALTIME_PUT_CALL_RATIO`: `RealtimePutCallRatioRequest`, `realtimePutCallRatio(symbol:)` and the `PutCallRatio` model, with the full-chain ratio (`Double`) and the ratio per expiration date (`Double?`, `nil` when Alpha Vantage sends `null`), plus `ratio(for:)` to look one up.
- `HISTORICAL_PUT_CALL_RATIO`: `HistoricalPutCallRatioRequest` and `historicalPutCallRatio(symbol:date:)`, returning `PutCallRatio` with its trading `date` set. Dates before 2008-01-01 throw `AlphaVantageError.invalid`.
- `REALTIME_VOLUME_OPEN_INTEREST_RATIO`: `RealtimeVolumeOpenInterestRatioRequest`, `realtimeVolumeOpenInterestRatio(symbol:)` and the `VolumeOpenInterestRatio` model, with the ratio (`Double?`) for every contract in the chain. A `null` ratio, common for contracts without open interest, decodes as `nil`.
- `HISTORICAL_OPTIONS` (premium): `HistoricalOptionsRequest` and `historicalOptions(symbol:date:contract:expiration:)`, returning `OptionContract`s with implied volatility and greeks for any trading day since 2008-01-01. A `date` before then throws `AlphaVantageError.invalid` without a request being sent.
- `HISTORICAL_VOLUME_OPEN_INTEREST_RATIO`: `HistoricalVolumeOpenInterestRatioRequest` and `historicalVolumeOpenInterestRatio(symbol:date:)`, returning `VolumeOpenInterestRatio` with its trading `date` set. Dates before 2008-01-01 throw `AlphaVantageError.invalid`.
- `NEWS_SENTIMENT` (premium): `NewsSentimentRequest` and `newsSentiment(tickers:topics:timeFrom:timeTo:sort:limit:)`, with the `NewsSentiment`, `NewsArticle`, `NewsSentimentLabel` and `NewsSort` types. Publication times are parsed as UTC, and `timeFrom`/`timeTo` are sent in UTC. The request throws `AlphaVantageError.invalid` for a `limit` outside 1–1000, empty or malformed ticker and topic lists, or `timeTo` before `timeFrom`.
- `NewsTopics.displayName` and `NewsTopics(responseName:)`. `NewsTopics` now decodes from either the query value (`retail_wholesale`) or the display name (`Retail & Wholesale`), since responses use both.
- `EARNINGS_CALL_TRANSCRIPT`: `EarningsCallTranscriptRequest`, `earningsCallTranscript(symbol:quarter:)` and the `EarningsCallTranscript` model, with each turn's speaker, title, content and sentiment (`Double`). Quarters before 2010Q1 throw `AlphaVantageError.invalid`.
- `FiscalQuarter`, a validated `YYYYQn` fiscal quarter.
- `INSIDER_TRANSACTIONS`: `InsiderTransactionsRequest`, `insiderTransactions(symbol:from:)` and the `InsiderTransaction` model (shares and share price as `Decimal`, plus `value`). `InsiderTransactionCode` covers the eight codes Alpha Vantage documents and the other SEC Form 4 codes, with `isOpenMarketTrade` and `isEquityCompensation`.
- `CONGRESS_TRADES`: `CongressTradesRequest`, `congressTrades(symbol:bioguideID:)` and the `CongressTrades`/`CongressTrade` models. Disclosed amount ranges are `Decimal` (`amountRange`); chamber, transaction type, owner and ticker source are enums; inconsistent fields (`assetTypeCode`, `party`, `filingStatus`) stay raw strings; paper-filing OCR details are grouped in `extraction`. The request requires a symbol, a Bioguide ID, or both.
- `INSTITUTIONAL_HOLDINGS`: `InstitutionalHoldingsRequest`, `institutionalHoldings(symbol:)` and the `InstitutionalHoldings`/`InstitutionalHolding` models: the ownership summary (holders and shares increased, decreased and unchanged; ownership in percentage points) and every holder, with `ChangeType` (`increased`, `decreased`, `unchanged`, `initiated`, `soldOut`). A change percentage of `n/a`, sent for new positions, decodes as `nil`.
- `MarketDay`, a validated `YYYY-MM-DD` trading day used for option expirations and quote dates.
- `INDEX_CATALOG`: `IndexCatalogRequest` and `indexCatalog()`, returning every supported index symbol mapped to its long-form name (`[MarketIndex: String]`). An error or rate-limit notice throws `AlphaVantageError` with its message even when the transformer is used directly, since it would otherwise decode as a one-entry catalog.
- `INDEX_DATA` (premium): `IndexDataRequest`, `indexData(symbol:interval:)`, the `IndexTimeSeries` and `IndexBar` models, `IndexInterval` (`daily`, `weekly`, `monthly`) and `MarketIndex`, with constants for `DJI`, `SPX`, `COMP`, `NDX`, `VIX` and `RUT` and support for any other catalog symbol.
- `REALTIME_BULK_BID_ASK_PRICES` (premium): `RealtimeBulkBidAskRequest`, `realtimeBulkBidAsk(symbols:)` and the `RealtimeBidAsk` model (bid and ask price and size, plus `spread`). Same 1–100 symbol validation as bulk quotes.
- `REALTIME_BULK_QUOTES` (premium): `RealtimeBulkQuotesRequest`, `realtimeBulkQuotes(symbols:)` and the `RealtimeBulkQuote` model, with optional extended-hours fields. The request throws `AlphaVantageError.invalid` for an empty list, more than 100 symbols, or a symbol that is empty or contains a comma, instead of letting Alpha Vantage silently drop symbols past the 100th.
- `TIME_SERIES_DAILY_ADJUSTED` (premium): `TimeSeriesDailyAdjustedRequest`, `timeSeriesDailyAdjusted(symbol:outputSize:entitlement:)`, and the `TimeSeriesDailyAdjusted` and `DailyAdjustedQuote` models with adjusted close, dividend amount and split coefficient.
- `TIME_SERIES_WEEKLY_ADJUSTED`: `TimeSeriesWeeklyAdjustedRequest`, `timeSeriesWeeklyAdjusted(symbol:)`, and the `TimeSeriesWeeklyAdjusted` and `PeriodAdjustedQuote` models with adjusted close and weekly dividend amount.
- `TIME_SERIES_MONTHLY_ADJUSTED`: `TimeSeriesMonthlyAdjustedRequest`, `timeSeriesMonthlyAdjusted(symbol:)` and the `TimeSeriesMonthlyAdjusted` model, using `PeriodAdjustedQuote`.
- `TopGainersLosersRequest` and `topGainersLosers` accept an optional `entitlement` (`.realtime` or `.delayed`, premium). It is not sent when `nil`; existing calls are unchanged.
- `TopGainersLosers.lastUpdatedDate`: `lastUpdated` as a `Date`, interpreted in the time zone the string names (for example `US/Eastern`). `nil` if it doesn't parse. `lastUpdated` itself is unchanged.
- `GlobalQuoteRequest` and `globalQuote` accept an optional `entitlement` (`.realtime` or `.delayed`, premium). It is not sent when `nil`.
- `TimeSeriesDailyRequest` and `timeSeriesDaily` accept an optional `outputSize` (`.full` requires a premium key). It is not sent when `nil`.
- `Entitlement` (`realtime`, `delayed`) and `YearMonth`, a validated `YYYY-MM` month.
- `APIKeyModifier`, an `HTTPRequestModifier` that adds the `apikey` query parameter. It only sends the key to `www.alphavantage.co` and throws if the key is empty.

### Fixed
- Dates from `GLOBAL_QUOTE`, `TIME_SERIES_DAILY`, `TIME_SERIES_WEEKLY` and `TIME_SERIES_MONTHLY` were parsed with the format `yyyy-mm-dd`, where `mm` is minutes, so every month decoded as January. They now use `yyyy-MM-dd`.
- Number fields in `GlobalQuote`, `IntradayQuote` (daily, weekly, monthly and intraday bars), `TopGainersLosers.Ticker` and `SearchSymbol` silently decoded unparseable values as `0`. They now throw `DecodingError`. Number parsing also requires the whole string to be numeric: `Decimal(string:)` accepted `"12abc"` as 12 and `"1.2.3"` as 1.2, which affected the adjusted bar types too. Percentages must end in `%`.
- `GlobalQuote.changePercent` was parsed with the device's locale, so in locales such as German or French `"0.2501%"` failed to parse and silently became `0`. It now uses `en_US_POSIX`.
- Date formatters use the `en_US_POSIX` locale, so device settings such as a 12-hour clock or a non-Gregorian calendar can't break parsing.
- Dates and timestamps are parsed in the market's time zone instead of the device's. Metadata `lastRefreshed` uses the response's `Time Zone`. `GlobalQuote.latestTradingDay`, which has no zone in the response, uses US/Eastern. Previously a device outside Eastern time got the wrong instant, and near midnight the wrong day.
- `SearchSymbol.timeZone` was always the device's time zone, because Alpha Vantage sends fixed offsets such as `UTC-05` that `TimeZone(identifier:)` can't parse. It now parses `UTC±hh`, `UTC±h.h` and `UTC±hh:mm` offsets as well as named zones, and an unrecognised value throws `DecodingError`. Offsets are fixed and don't follow daylight saving time.
- An unrecognised `Time Zone` falls back to US/Eastern instead of the device's zone, and an unparseable date now throws `DecodingError` instead of decoding.

### Changed
- **Breaking:** `AlphaVantageError` has new cases, `errorMessage(String)` and `information(String)`. Exhaustive `switch` statements over it need to handle them.
- **Breaking:** `GlobalMarketStatus.Market.marketType` is now the enum `MarketType` (`.equity`, `.forex`, `.cryptocurrency`) and `currentStatus` is the enum `Status` (`.open`, `.closed`), instead of `String`. A new `isOpen` property is `true` when the venue is open. Decoding throws for a value the enums don't know.
- **Breaking:** `Function` has new cases, `realtimeBulkQuotes`, `realtimeBulkBidAskPrices`, `indexData`, `indexCatalog`, `realtimeOptions`, `realtimePutCallRatio`, `realtimeVolumeOpenInterestRatio`, `historicalOptions`, `historicalPutCallRatio`, `historicalVolumeOpenInterestRatio`, `earningsCallTranscript`, `insiderTransactions`, `congressTrades` and `institutionalHoldings`. Exhaustive `switch` statements over `Function` need to handle them.
- **Breaking:** `TopGainersLosers.Ticker.changePercentage` is now `Double` (percentage points, `"201.3333%"` is `201.3333`) instead of `Decimal`. Currency values are `Decimal` throughout; percentages and scores (`GlobalQuote.changePercent`, `SearchSymbol.matchScore`) are `Double`.
- **Breaking:** Dropped the `get` prefix from the client methods: `globalQuote`, `timeSeriesIntraday`, `timeSeriesDaily`, `timeSeriesWeekly`, `timeSeriesMonthly`, `symbolSearch`, `globalMarketStatus` and `topGainersLosers`.
- **Breaking:** Renamed the request types from `*Requestable` to `*Request` (for example `GlobalQuoteRequestable` is now `GlobalQuoteRequest`).
- **Breaking:** `AlphaVantage` now gets its API key from an `APIKeyModifier` in `requestModifiers`. Removed `apiKey`, `apiKitQueryItem`, `init(session:)` and `init(apiKey:session:)`. Create an `APIKeyModifier` yourself and pass it to `init(session:requestModifiers:)`; the client no longer holds the key.
- **Breaking:** `AlphaVantage` is now a `final class` and checked `Sendable` (previously `@unchecked Sendable`).
- **Breaking:** Raised minimum platforms to iOS 18, tvOS 18, macOS 15, watchOS 11, Mac Catalyst 18 and visionOS 2, as required by HTTPRequestable 0.80.
- **Breaking:** Request types now conform to `HTTPRequestConfigurable` (HTTPRequestable 0.80) instead of `HTTPRequestable`. `queryItems` is non-optional `[URLQueryItem]`, and the separate static and instance `transformer` properties are merged into a single instance `responseDataTransformer` that takes only `Data`.
- `GlobalQuoteRequest.queryItems` is now an array instead of a `Set`.
- Request types now use HTTPRequestable's `@Endpoint` macro. Building the package compiles swift-syntax, and Xcode asks you to trust the HTTPRequestable macro the first time.
- Updated HTTPRequestable to 0.80.0 and swift-http-types to 1.8.0.
- Package now uses swift-tools-version 6.0 and builds in the Swift 6 language mode.
