# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Added
- `TimeSeriesIntradayRequest` and `timeSeriesIntraday` accept the optional `adjusted`, `extendedHours`, `month`, `outputSize` and `entitlement` parameters. Parameters left `nil` are not sent. Existing calls are unchanged.
- `TIME_SERIES_DAILY_ADJUSTED` (premium): `TimeSeriesDailyAdjustedRequest`, `timeSeriesDailyAdjusted(symbol:outputSize:entitlement:)`, and the `TimeSeriesDailyAdjusted` and `DailyAdjustedQuote` models with adjusted close, dividend amount and split coefficient.
- `TimeSeriesDailyRequest` and `timeSeriesDaily` accept an optional `outputSize` (`.full` requires a premium key). It is not sent when `nil`.
- `Entitlement` (`realtime`, `delayed`) and `YearMonth`, a validated `YYYY-MM` month.
- `APIKeyModifier`, an `HTTPRequestModifier` that adds the `apikey` query parameter. It only sends the key to `www.alphavantage.co` and throws if the key is empty.

### Changed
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
