# ``AlphaVantage``

A Swift client for the Alpha Vantage market data API.

## Overview

AlphaVantage covers all 128 functions of the [Alpha Vantage API](https://www.alphavantage.co/documentation/): stock
quotes and time series, options, fundamentals, news and other Alpha Intelligence data, forex, crypto, commodities,
economic indicators and the 53 technical indicators.

Every call is an `async` method on ``AlphaVantage/AlphaVantage`` that returns a `Sendable`, `Codable` model.
Decoding is strict: a value that isn't a valid number, date or timestamp fails to decode instead of becoming `0` or a
guess. Money is `Decimal`; percentages and scores are `Double`.

```swift
import AlphaVantage

let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "YOUR_KEY")])
let quote = try await api.globalQuote(symbol: "IBM")
```

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:ManagingTheAPIKey>
- ``AlphaVantage/AlphaVantage``
- ``APIKeyModifier``
- ``APIKeyProvider``

### Errors and Rate Limits

- <doc:HandlingErrors>
- ``AlphaVantageError``
- ``AlphaVantageNoticeInterceptor``

### Dates and Times

- <doc:DatesAndTimes>
- ``MarketDay``
- ``MarketTimestamp``
- ``YearMonth``

### Stock Quotes and Time Series

- ``AdjustedStockBar``
- ``AdjustedStockTimeSeries``
- ``IntradayInterval``
- ``StockBar``
- ``StockTimeSeries``
- ``GlobalQuote``
- ``GlobalQuoteResponse``
- ``RealtimeBidAsk``
- ``RealtimeBulkQuote``
- ``SearchSymbol``
- ``SymbolSearchResponse``
- ``GlobalMarketStatus``

### Options

- ``OptionContract``
- ``OptionType``
- ``PutCallRatio``
- ``VolumeOpenInterestRatio``

### Alpha Intelligence

- ``EarningsCallTranscript``
- ``NewsArticle``
- ``NewsSentiment``
- ``NewsSentimentLabel``
- ``NewsSort``
- ``TopGainersLosers``
- ``InsiderTransaction``
- ``InsiderTransactionCode``
- ``InstitutionalHolding``
- ``InstitutionalHoldings``
- ``CongressTrade``
- ``CongressTrades``
- ``Politician``
- ``AnalyticsCalculation``
- ``AnalyticsFixedWindow``
- ``AnalyticsInterval``
- ``AnalyticsMatrix``
- ``AnalyticsMetadata``
- ``AnalyticsOHLC``
- ``AnalyticsRange``
- ``AnalyticsSlidingWindow``

### Fundamentals and Calendars

- ``AnnualEarnings``
- ``BalanceSheet``
- ``CashFlow``
- ``CompanyLogo``
- ``CompanyOverview``
- ``Dividend``
- ``Dividends``
- ``ETFProfile``
- ``Earnings``
- ``EarningsCalendarHorizon``
- ``EarningsEstimate``
- ``EarningsEstimates``
- ``FinancialStatements``
- ``IncomeStatement``
- ``ListedSecurity``
- ``ListingState``
- ``QuarterlyEarnings``
- ``ReportTime``
- ``SharesOutstanding``
- ``SharesOutstandingQuarter``
- ``Split``
- ``Splits``
- ``UpcomingEarnings``
- ``UpcomingIPO``

### Market Indices

- ``IndexBar``
- ``IndexInterval``
- ``IndexTimeSeries``
- ``MarketIndex``

### Forex and Crypto

- ``CurrencyExchangeRate``
- ``ForexBar``
- ``ForexPeriod``
- ``ForexTimeSeries``
- ``CryptoBar``
- ``CryptoPeriod``
- ``CryptoTimeSeries``

### Commodities

- ``Commodity``
- ``Energy``
- ``PreciousMetal``
- ``PreciousMetalHistory``
- ``PreciousMetalPrice``
- ``PreciousMetalSpotPrice``

### Economic Indicators

- ``CPIInterval``
- ``EconomicIndicator``
- ``RealGDPInterval``
- ``TreasuryMaturity``

### Technical Indicators

- ``IndicatorInterval``
- ``MovingAverageType``
- ``SeriesType``
- ``TechnicalIndicator``
- ``TechnicalIndicatorSeries``
- ``TechnicalIndicatorValue``

### Common Types

- ``Function``
- ``DailySeriesInterval``
- ``EconomicDataPoint``
- ``EconomicSeries``
- ``Entitlement``
- ``FiscalQuarter``
- ``MonthlySeriesInterval``
- ``NewsTopics``
- ``OutputSize``
- ``SeriesInterval``

### Requests

Send these yourself when you need more control than the client methods give.

- ``AnalyticsFixedWindowRequest``
- ``AnalyticsSlidingWindowRequest``
- ``BalanceSheetRequest``
- ``CPIRequest``
- ``CashFlowRequest``
- ``CommodityPriceRequest``
- ``CompanyLogoRequest``
- ``CompanyOverviewRequest``
- ``CongressTradesRequest``
- ``CryptoTimeSeriesRequest``
- ``CurrencyExchangeRateRequest``
- ``DividendsRequest``
- ``ETFProfileRequest``
- ``EarningsCalendarRequest``
- ``EarningsCallTranscriptRequest``
- ``EarningsEstimatesRequest``
- ``EarningsRequest``
- ``EconomicIndicatorRequest``
- ``EnergyPriceRequest``
- ``FederalFundsRateRequest``
- ``ForexTimeSeriesRequest``
- ``GlobalMarketStatusRequest``
- ``GlobalQuoteRequest``
- ``GoldSilverHistoryRequest``
- ``GoldSilverSpotRequest``
- ``HistoricalOptionsRequest``
- ``HistoricalPutCallRatioRequest``
- ``HistoricalVolumeOpenInterestRatioRequest``
- ``IPOCalendarRequest``
- ``IncomeStatementRequest``
- ``IndexCatalogRequest``
- ``IndexDataRequest``
- ``InsiderTransactionsRequest``
- ``InstitutionalHoldingsRequest``
- ``ListingStatusRequest``
- ``NewsSentimentRequest``
- ``PoliticianMetadataRequest``
- ``RealGDPRequest``
- ``RealtimeBulkBidAskRequest``
- ``RealtimeBulkQuotesRequest``
- ``RealtimeOptionsRequest``
- ``RealtimePutCallRatioRequest``
- ``RealtimeVolumeOpenInterestRatioRequest``
- ``SharesOutstandingRequest``
- ``SplitsRequest``
- ``SymbolSearchRequest``
- ``TechnicalIndicatorRequest``
- ``TimeSeriesDailyAdjustedRequest``
- ``TimeSeriesDailyRequest``
- ``TimeSeriesIntradayRequest``
- ``TimeSeriesMonthlyAdjustedRequest``
- ``TimeSeriesMonthlyRequest``
- ``TimeSeriesWeeklyAdjustedRequest``
- ``TimeSeriesWeeklyRequest``
- ``TopGainersLosersRequest``
- ``TreasuryYieldRequest``
