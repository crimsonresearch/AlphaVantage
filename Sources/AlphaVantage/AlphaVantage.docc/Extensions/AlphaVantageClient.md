# ``AlphaVantage/AlphaVantage``

## Topics

### Creating a Client

- ``init(session:requestModifiers:interceptors:)``
- ``session``
- ``requestModifiers``
- ``interceptors``
- ``retryPolicy``

### Core Stocks

- ``globalQuote(symbol:entitlement:)``
- ``timeSeriesIntraday(symbol:interval:adjusted:extendedHours:month:outputSize:entitlement:)``
- ``timeSeriesDaily(symbol:outputSize:)``
- ``timeSeriesDailyAdjusted(symbol:outputSize:entitlement:)``
- ``timeSeriesWeekly(symbol:)``
- ``timeSeriesWeeklyAdjusted(symbol:)``
- ``timeSeriesMonthly(symbol:)``
- ``timeSeriesMonthlyAdjusted(symbol:)``
- ``realtimeBulkQuotes(symbols:)``
- ``realtimeBulkBidAsk(symbols:)``
- ``symbolSearch(query:)``
- ``globalMarketStatus()``

### Options

- ``realtimeOptions(symbol:requireGreeks:contract:expiration:)``
- ``historicalOptions(symbol:date:contract:expiration:)``
- ``realtimePutCallRatio(symbol:)``
- ``historicalPutCallRatio(symbol:date:)``
- ``realtimeVolumeOpenInterestRatio(symbol:)``
- ``historicalVolumeOpenInterestRatio(symbol:date:)``

### Alpha Intelligence

- ``newsSentiment(tickers:topics:timeFrom:timeTo:sort:limit:)``
- ``earningsCallTranscript(symbol:quarter:)``
- ``topGainersLosers(entitlement:)``
- ``insiderTransactions(symbol:from:)``
- ``institutionalHoldings(symbol:)``
- ``congressTrades(symbol:bioguideID:)``
- ``politicianMetadata()``
- ``analyticsFixedWindow(symbols:range:interval:ohlc:calculations:)``
- ``analyticsSlidingWindow(symbols:range:interval:ohlc:windowSize:calculations:)``

### Fundamentals and Calendars

- ``companyOverview(symbol:)``
- ``companyLogo(symbol:)``
- ``etfProfile(symbol:)``
- ``dividends(symbol:)``
- ``splits(symbol:)``
- ``incomeStatement(symbol:)``
- ``balanceSheet(symbol:)``
- ``cashFlow(symbol:)``
- ``sharesOutstanding(symbol:)``
- ``earnings(symbol:)``
- ``earningsEstimates(symbol:)``
- ``listingStatus(date:state:)``
- ``earningsCalendar(symbol:horizon:)``
- ``ipoCalendar()``

### Market Indices

- ``indexCatalog()``
- ``indexData(symbol:interval:)``

### Forex and Crypto

- ``currencyExchangeRate(from:to:)``
- ``forexTimeSeries(from:to:period:)``
- ``cryptoTimeSeries(symbol:market:period:)``

### Commodities

- ``energyPrices(_:interval:)``
- ``commodityPrices(_:interval:)``
- ``goldSilverSpot(_:)``
- ``goldSilverHistory(_:interval:)``

### Economic Indicators

- ``realGDP(interval:)``
- ``treasuryYield(interval:maturity:)``
- ``federalFundsRate(interval:)``
- ``cpi(interval:)``
- ``economicIndicator(_:)``

### Technical Indicators

- ``technicalIndicator(_:symbol:interval:month:entitlement:)``
