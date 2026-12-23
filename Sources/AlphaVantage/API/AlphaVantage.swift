//
//  AlphaVantage.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

/// Client for the Alpha Vantage API.
///
/// The client does not hold an API key. Create an ``APIKeyModifier`` and pass it in
/// `requestModifiers`; it adds the key to each request:
///
/// ```swift
/// let api = AlphaVantage(requestModifiers: [APIKeyModifier(apiKey: "demo")])
/// ```
///
/// To supply the key when each request is sent instead, use an ``APIKeyProvider`` or a closure:
/// `APIKeyModifier { try await keychain.alphaVantageKey() }`.
public final class AlphaVantage: HTTPTransferable, Sendable {
  public let session: URLSession

  /// Modifiers applied to every outgoing request, in order.
  public let requestModifiers: [any HTTPRequestModifier]

  /// Interceptors applied to every response. The first is always an ``AlphaVantageNoticeInterceptor``,
  /// which turns Alpha Vantage's error and rate-limit notices into ``AlphaVantageError``.
  public let interceptors: [any HTTPInterceptor]

  /// Retry policy for failed requests. `nil` disables retries.
  public var retryPolicy: RetryPolicy? { nil }

  /// Creates a client.
  ///
  /// - Parameters:
  ///   - session: The URL session used to send requests. Defaults to `.shared`.
  ///   - requestModifiers: Modifiers applied to every request, in order. Include an
  ///     ``APIKeyModifier``; without one, requests are sent without an API key and
  ///     Alpha Vantage rejects them.
  ///   - interceptors: Additional response interceptors, applied after the notice interceptor.
  public init(session: URLSession = .shared, requestModifiers: [any HTTPRequestModifier],
              interceptors: [any HTTPInterceptor] = [])
  {
    self.session = session
    self.requestModifiers = requestModifiers
    self.interceptors = [AlphaVantageNoticeInterceptor()] + interceptors
  }

  /// Fetches the latest price and volume for one ticker.
  ///
  /// - Parameters:
  ///   - symbol: Global ticker, for example `IBM` or `300135.SHZ`.
  ///   - entitlement: `.realtime` or `.delayed` US market data (premium). Left `nil`, end-of-day data.
  /// - Returns: The decoded quote.
  /// - Throws: Network, HTTP or decoding errors.
  public func globalQuote(symbol: String, entitlement: Entitlement? = nil) async throws -> GlobalQuote {
    try await object(for: GlobalQuoteRequest(symbol: symbol, entitlement: entitlement))
  }

  /// Fetches intraday OHLCV bars. Optional parameters left `nil` are not sent; see
  /// ``TimeSeriesIntradayRequest/init(symbol:interval:adjusted:extendedHours:month:outputSize:entitlement:)``.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM`.
  ///   - interval: Time between two consecutive data points.
  ///   - adjusted: `false` returns raw (as-traded) values.
  ///   - extendedHours: `false` returns regular trading hours only.
  ///   - month: A month in history to query, since 2000-01.
  ///   - outputSize: `.compact` (latest 100 points) or `.full`.
  ///   - entitlement: `.realtime` or `.delayed` data (premium).
  /// - Returns: The decoded time series, for example ``TimeSeriesIntraday5Min``.
  /// - Throws: Network, HTTP or decoding errors.
  public func timeSeriesIntraday<T: Decodable>(symbol: String, interval: IntradayInterval, adjusted: Bool? = nil,
                                               extendedHours: Bool? = nil, month: YearMonth? = nil,
                                               outputSize: OutputSize? = nil, entitlement: Entitlement? = nil) async throws -> T
  {
    try await object(for: TimeSeriesIntradayRequest<T>(symbol: symbol, interval: interval, adjusted: adjusted,
                                                       extendedHours: extendedHours, month: month,
                                                       outputSize: outputSize, entitlement: entitlement))
  }

  /// Fetches raw (as-traded) daily OHLCV bars.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  ///   - outputSize: `.compact` (latest 100 points, the default) or `.full` (25+ years, premium).
  ///     Left `nil`, it is not sent.
  /// - Returns: The decoded daily time series.
  /// - Throws: Network, HTTP or decoding errors.
  public func timeSeriesDaily(symbol: String, outputSize: OutputSize? = nil) async throws -> TimeSeriesDaily {
    try await object(for: TimeSeriesDailyRequest(symbol: symbol, outputSize: outputSize))
  }

  /// Fetches realtime quotes for up to 100 US-traded symbols, including extended hours. Premium.
  ///
  /// - Parameter symbols: 1 to 100 symbols, for example `["MSFT", "AAPL", "IBM"]`.
  /// - Returns: One quote per symbol Alpha Vantage returned.
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, or network, HTTP or
  ///   decoding errors.
  public func realtimeBulkQuotes(symbols: [String]) async throws -> [RealtimeBulkQuote] {
    try await object(for: RealtimeBulkQuotesRequest(symbols: symbols))
  }

  /// Fetches the realtime US options chain for a symbol, sorted by expiration and then strike. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - requireGreeks: `true` adds implied volatility and greeks.
  ///   - contract: One OCC contract ID instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day (today or later).
  /// - Returns: The matching contracts.
  /// - Throws: `AlphaVantageError.invalid` for an empty `contract`, or network, HTTP or decoding errors.
  public func realtimeOptions(symbol: String, requireGreeks: Bool? = nil, contract: String? = nil,
                              expiration: MarketDay? = nil) async throws -> [OptionContract]
  {
    try await object(for: RealtimeOptionsRequest(symbol: symbol, requireGreeks: requireGreeks, contract: contract,
                                                 expiration: expiration))
  }

  /// Fetches the full options chain for a symbol on one trading day, with implied volatility and greeks. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  ///   - contract: One OCC contract ID instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day.
  /// - Returns: The contracts, sorted by expiration and then strike.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01 or an empty `contract`, or network,
  ///   HTTP or decoding errors.
  public func historicalOptions(symbol: String, date: MarketDay? = nil, contract: String? = nil,
                                expiration: MarketDay? = nil) async throws -> [OptionContract]
  {
    try await object(for: HistoricalOptionsRequest(symbol: symbol, date: date, contract: contract, expiration: expiration))
  }

  /// Fetches realtime put-call ratios for a symbol's whole option chain and per expiration date.
  ///
  /// - Parameter symbol: Underlying equity, for example `IBM`.
  /// - Returns: The full-chain ratio and the ratio per expiration, earliest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func realtimePutCallRatio(symbol: String) async throws -> PutCallRatio {
    try await object(for: RealtimePutCallRatioRequest(symbol: symbol))
  }

  /// Fetches put-call ratios for a symbol's whole option chain and per expiration date, on one trading day.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  /// - Returns: The ratios, with `date` set to the trading day they are for.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01, or network, HTTP or decoding errors.
  public func historicalPutCallRatio(symbol: String, date: MarketDay? = nil) async throws -> PutCallRatio {
    try await object(for: HistoricalPutCallRatioRequest(symbol: symbol, date: date))
  }

  /// Fetches the realtime volume-to-open-interest ratio for every contract in a symbol's option chain.
  ///
  /// - Parameter symbol: Underlying equity, for example `NVDA`.
  /// - Returns: One ratio per contract, sorted by expiration and then strike. A ratio is `nil` when none is reported.
  /// - Throws: Network, HTTP or decoding errors.
  public func realtimeVolumeOpenInterestRatio(symbol: String) async throws -> VolumeOpenInterestRatio {
    try await object(for: RealtimeVolumeOpenInterestRatioRequest(symbol: symbol))
  }

  /// Fetches the volume-to-open-interest ratio for every contract in a symbol's option chain, on one trading day.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `NVDA`.
  ///   - date: Trading day, from 2008-01-01. `nil` returns the previous trading session.
  /// - Returns: One ratio per contract, with `date` set. A ratio is `nil` when none is reported.
  /// - Throws: `AlphaVantageError.invalid` for a date before 2008-01-01, or network, HTTP or decoding errors.
  public func historicalVolumeOpenInterestRatio(symbol: String, date: MarketDay? = nil) async throws -> VolumeOpenInterestRatio {
    try await object(for: HistoricalVolumeOpenInterestRatioRequest(symbol: symbol, date: date))
  }

  /// Fetches live and historical market news with sentiment. Premium.
  ///
  /// - Parameters:
  ///   - tickers: Only articles mentioning all of these, for example `["COIN", "CRYPTO:BTC", "FOREX:USD"]`.
  ///   - topics: Only articles covering all of these topics.
  ///   - timeFrom: Only articles published at or after this time (UTC, to the minute).
  ///   - timeTo: Only articles published at or before this time.
  ///   - sort: Result order; Alpha Vantage defaults to latest first.
  ///   - limit: Most articles, `1` to `1000`; Alpha Vantage defaults to `50`.
  /// - Returns: The matching articles.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, or network, HTTP or decoding errors.
  public func newsSentiment(tickers: [String]? = nil, topics: [NewsTopics]? = nil, timeFrom: Date? = nil,
                            timeTo: Date? = nil, sort: NewsSort? = nil, limit: Int? = nil) async throws -> NewsSentiment
  {
    try await object(for: NewsSentimentRequest(tickers: tickers, topics: topics, timeFrom: timeFrom, timeTo: timeTo,
                                               sort: sort, limit: limit))
  }

  /// Fetches a company's earnings call transcript for one fiscal quarter, with turn-by-turn sentiment.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - quarter: Fiscal quarter, from 2010Q1.
  /// - Returns: The transcript, turns in order.
  /// - Throws: `AlphaVantageError.invalid` for a quarter before 2010Q1, or network, HTTP or decoding errors.
  public func earningsCallTranscript(symbol: String, quarter: FiscalQuarter) async throws -> EarningsCallTranscript {
    try await object(for: EarningsCallTranscriptRequest(symbol: symbol, quarter: quarter))
  }

  /// Fetches latest and historical insider transactions for a company.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - from: Only transactions on or after this day. `nil` returns all.
  /// - Returns: The transactions, newest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func insiderTransactions(symbol: String, from: MarketDay? = nil) async throws -> [InsiderTransaction] {
    try await object(for: InsiderTransactionsRequest(symbol: symbol, from: from))
  }

  /// Fetches stock trades disclosed by US congressional representatives, for a stock, a politician, or both.
  ///
  /// - Parameters:
  ///   - symbol: Stock symbol, for example `AAPL`.
  ///   - bioguideID: Politician's Bioguide ID, for example `S000510`.
  /// - Returns: The trades, newest transaction first.
  /// - Throws: `AlphaVantageError.invalid` unless at least one of `symbol` and `bioguideID` is given, or network,
  ///   HTTP or decoding errors.
  public func congressTrades(symbol: String? = nil, bioguideID: String? = nil) async throws -> CongressTrades {
    try await object(for: CongressTradesRequest(symbol: symbol, bioguideID: bioguideID))
  }

  /// Fetches institutional ownership and holdings for an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The ownership summary and every institutional holder, most shares first.
  /// - Throws: Network, HTTP or decoding errors.
  public func institutionalHoldings(symbol: String) async throws -> InstitutionalHoldings {
    try await object(for: InstitutionalHoldingsRequest(symbol: symbol))
  }

  /// Calculates return analytics (mean, variance, correlation and more) for symbols over one window.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5).
  ///   - range: The data range.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use; Alpha Vantage defaults to close.
  ///   - calculations: Metrics to calculate.
  /// - Returns: The metadata and each calculation's result.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, `AlphaVantageError.errorMessage` if Alpha
  ///   Vantage rejects the request, or network, HTTP or decoding errors.
  public func analyticsFixedWindow(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval,
                                   ohlc: AnalyticsOHLC? = nil, calculations: [AnalyticsCalculation]) async throws -> AnalyticsFixedWindow
  {
    try await object(for: AnalyticsFixedWindowRequest(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                      calculations: calculations))
  }

  /// Calculates running return analytics (moving mean, variance, correlation and more) over sliding windows.
  ///
  /// - Parameters:
  ///   - symbols: 1 to 50 symbols (free keys: up to 5).
  ///   - range: The data range.
  ///   - interval: Time between data points.
  ///   - ohlc: Price to use; Alpha Vantage defaults to close.
  ///   - windowSize: Data points per window, at least 10.
  ///   - calculations: Metrics to calculate; free keys may request one per call.
  /// - Returns: The metadata and each calculation's running series.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters, `AlphaVantageError.errorMessage` if Alpha
  ///   Vantage rejects the request, or network, HTTP or decoding errors.
  public func analyticsSlidingWindow(symbols: [String], range: AnalyticsRange, interval: AnalyticsInterval,
                                     ohlc: AnalyticsOHLC? = nil, windowSize: Int,
                                     calculations: [AnalyticsCalculation]) async throws -> AnalyticsSlidingWindow
  {
    try await object(for: AnalyticsSlidingWindowRequest(symbols: symbols, range: range, interval: interval, ohlc: ohlc,
                                                        windowSize: windowSize, calculations: calculations))
  }

  /// Fetches company information, financial ratios and key metrics for an equity.
  ///
  /// Alpha Vantage generally refreshes the data on the day a company reports earnings.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The company overview. Metrics Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors. An unknown symbol throws `DecodingError`.
  public func companyOverview(symbol: String) async throws -> CompanyOverview {
    try await object(for: CompanyOverviewRequest(symbol: symbol))
  }

  /// Fetches the locations of a company's logo as PNG and SVG. The images themselves are not downloaded.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The logo's PNG and SVG URLs.
  /// - Throws: Network, HTTP or decoding errors.
  public func companyLogo(symbol: String) async throws -> CompanyLogo {
    try await object(for: CompanyLogoRequest(symbol: symbol))
  }

  /// Fetches key metrics, sector allocation and holdings of an ETF.
  ///
  /// - Parameter symbol: ETF symbol, for example `QQQ`.
  /// - Returns: The ETF's profile. Metrics Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func etfProfile(symbol: String) async throws -> ETFProfile {
    try await object(for: ETFProfileRequest(symbol: symbol))
  }

  /// Fetches historical and declared future dividends of an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: Each dividend, latest first. Dates Alpha Vantage has no value for are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func dividends(symbol: String) async throws -> Dividends {
    try await object(for: DividendsRequest(symbol: symbol))
  }

  /// Fetches historical share splits of an equity.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: Each split, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func splits(symbol: String) async throws -> Splits {
    try await object(for: SplitsRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly income statements of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func incomeStatement(symbol: String) async throws -> FinancialStatements<IncomeStatement> {
    try await object(for: IncomeStatementRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly balance sheets of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func balanceSheet(symbol: String) async throws -> FinancialStatements<BalanceSheet> {
    try await object(for: BalanceSheetRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly cash flow statements of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly reports, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func cashFlow(symbol: String) async throws -> FinancialStatements<CashFlow> {
    try await object(for: CashFlowRequest(symbol: symbol))
  }

  /// Fetches quarterly basic and diluted shares outstanding of a company.
  ///
  /// - Parameter symbol: Company symbol, for example `MSFT`.
  /// - Returns: One entry per fiscal quarter, latest first. Counts Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func sharesOutstanding(symbol: String) async throws -> SharesOutstanding {
    try await object(for: SharesOutstandingRequest(symbol: symbol))
  }

  /// Fetches annual and quarterly earnings per share of a company, with estimates and surprise for quarters.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: The annual and quarterly earnings, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func earnings(symbol: String) async throws -> Earnings {
    try await object(for: EarningsRequest(symbol: symbol))
  }

  /// Fetches analysts' annual and quarterly EPS and revenue estimates for a company.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Returns: One estimate per fiscal period, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func earningsEstimates(symbol: String) async throws -> EarningsEstimates {
    try await object(for: EarningsEstimatesRequest(symbol: symbol))
  }

  /// Fetches active or delisted US stocks and ETFs, on the latest trading day or a day in history.
  ///
  /// - Parameters:
  ///   - date: Day to report listings for, from 2010-01-02. `nil` uses the latest trading day.
  ///   - state: `.active` or `.delisted` securities. `nil` uses Alpha Vantage's default, `.active`.
  /// - Returns: The securities, in the order sent (by symbol).
  /// - Throws: `AlphaVantageError.invalid` for a date before 2010-01-02, `AlphaVantageError.information` for a
  ///   notice such as a rate limit, or network, HTTP or decoding errors.
  public func listingStatus(date: MarketDay? = nil, state: ListingState? = nil) async throws -> [ListedSecurity] {
    try await object(for: ListingStatusRequest(date: date, state: state))
  }

  /// Fetches companies expected to report earnings in the next 3, 6 or 12 months.
  ///
  /// - Parameters:
  ///   - symbol: Only this company, for example `IBM`. `nil` returns every company.
  ///   - horizon: How far ahead to look. `nil` uses Alpha Vantage's default, `.threeMonths`.
  /// - Returns: The upcoming reports, in the order sent (by report date).
  /// - Throws: `AlphaVantageError.information` for a notice such as a rate limit, or network, HTTP or decoding errors.
  public func earningsCalendar(symbol: String? = nil, horizon: EarningsCalendarHorizon? = nil) async throws -> [UpcomingEarnings] {
    try await object(for: EarningsCalendarRequest(symbol: symbol, horizon: horizon))
  }

  /// Fetches initial public offerings expected in the next three months.
  ///
  /// - Returns: The upcoming IPOs, in the order sent (by date).
  /// - Throws: `AlphaVantageError.information` for a notice such as a rate limit, or network, HTTP or decoding errors.
  public func ipoCalendar() async throws -> [UpcomingIPO] {
    try await object(for: IPOCalendarRequest())
  }

  /// Fetches crude oil (WTI or Brent) or natural gas prices.
  ///
  /// - Parameters:
  ///   - energy: The commodity.
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The price series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func energyPrices(_ energy: Energy, interval: DailySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: EnergyPriceRequest(energy: energy, interval: interval))
  }

  /// Fetches global prices of a metal or agricultural commodity, or the global index of all commodities.
  ///
  /// - Parameters:
  ///   - commodity: The commodity.
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The price series, latest first. Values Alpha Vantage doesn't have, common before 1992, are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func commodityPrices(_ commodity: Commodity, interval: MonthlySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: CommodityPriceRequest(commodity: commodity, interval: interval))
  }

  /// Fetches the live spot price of gold or silver.
  ///
  /// - Parameter metal: Gold or silver.
  /// - Returns: The spot price and when it was taken.
  /// - Throws: Network, HTTP or decoding errors.
  public func goldSilverSpot(_ metal: PreciousMetal) async throws -> PreciousMetalSpotPrice {
    try await object(for: GoldSilverSpotRequest(metal: metal))
  }

  /// Fetches daily, weekly or monthly gold or silver prices.
  ///
  /// - Parameters:
  ///   - metal: Gold or silver.
  ///   - interval: Time between prices.
  /// - Returns: The prices, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func goldSilverHistory(_ metal: PreciousMetal, interval: DailySeriesInterval) async throws -> PreciousMetalHistory {
    try await object(for: GoldSilverHistoryRequest(metal: metal, interval: interval))
  }

  /// Fetches US real gross domestic product, in billions of dollars.
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.annual`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func realGDP(interval: RealGDPInterval? = nil) async throws -> EconomicSeries {
    try await object(for: RealGDPRequest(interval: interval))
  }

  /// Fetches the US Treasury yield for one maturity, in percent.
  ///
  /// - Parameters:
  ///   - interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  ///   - maturity: The maturity. `nil` uses Alpha Vantage's default, `.tenYears`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func treasuryYield(interval: DailySeriesInterval? = nil, maturity: TreasuryMaturity? = nil) async throws -> EconomicSeries {
    try await object(for: TreasuryYieldRequest(interval: interval, maturity: maturity))
  }

  /// Fetches the effective federal funds rate, in percent.
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The series, latest first.
  /// - Throws: Network, HTTP or decoding errors.
  public func federalFundsRate(interval: DailySeriesInterval? = nil) async throws -> EconomicSeries {
    try await object(for: FederalFundsRateRequest(interval: interval))
  }

  /// Fetches the US consumer price index for all urban consumers (1982–1984 = 100).
  ///
  /// - Parameter interval: Time between data points. `nil` uses Alpha Vantage's default, `.monthly`.
  /// - Returns: The series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func cpi(interval: CPIInterval? = nil) async throws -> EconomicSeries {
    try await object(for: CPIRequest(interval: interval))
  }

  /// Fetches a US economic indicator that takes no parameters: real GDP per capita, inflation, retail sales, durable
  /// goods orders, unemployment or nonfarm payroll.
  ///
  /// - Parameter indicator: The indicator.
  /// - Returns: The series, latest first. Values Alpha Vantage doesn't have are `nil`.
  /// - Throws: Network, HTTP or decoding errors.
  public func economicIndicator(_ indicator: EconomicIndicator) async throws -> EconomicSeries {
    try await object(for: EconomicIndicatorRequest(indicator: indicator))
  }

  /// Fetches a technical indicator, for example a 20-period SMA or MACD, for an equity or forex pair.
  ///
  /// ```swift
  /// let sma = try await api.technicalIndicator(.sma(timePeriod: 20, seriesType: .close), symbol: "IBM", interval: .daily)
  /// let latest = sma.values.first?.value
  /// ```
  ///
  /// - Parameters:
  ///   - indicator: The indicator and its parameters.
  ///   - symbol: Equity or forex pair, for example `IBM` or `USDEUR`.
  ///   - interval: Time between data points. VWAP takes intraday intervals only.
  ///   - month: For intraday intervals, a month of history since 2000-01. `nil` returns the latest days.
  ///   - entitlement: `.realtime` or `.delayed` data (premium). `nil` returns historical data.
  /// - Returns: The indicator's values, latest first.
  /// - Throws: `AlphaVantageError.invalid` for invalid parameters (see ``TechnicalIndicatorRequest``), or network,
  ///   HTTP or decoding errors. Decoding throws if a data point lacks one of the indicator's fields or has another.
  public func technicalIndicator(_ indicator: TechnicalIndicator, symbol: String, interval: IndicatorInterval,
                                 month: YearMonth? = nil, entitlement: Entitlement? = nil) async throws -> TechnicalIndicatorSeries
  {
    try await object(for: TechnicalIndicatorRequest(indicator: indicator, symbol: symbol, interval: interval, month: month,
                                                    entitlement: entitlement))
  }

  /// Fetches the realtime exchange rate between two currencies, physical or digital.
  ///
  /// ```swift
  /// let rate = try await api.currencyExchangeRate(from: "BTC", to: "EUR")
  /// print(rate.rate) // EUR per BTC
  /// ```
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `USD` or `BTC`.
  ///   - to: Destination currency code, for example `JPY` or `EUR`.
  /// - Returns: The rate, with bid and ask when Alpha Vantage has them.
  /// - Throws: `AlphaVantageError` for an error notice, such as an unknown currency, or network, HTTP or decoding errors.
  public func currencyExchangeRate(from: String, to: String) async throws -> CurrencyExchangeRate {
    try await object(for: CurrencyExchangeRateRequest(from: from, to: to))
  }

  /// Fetches open, high, low and close exchange rates of a currency pair: `FX_INTRADAY` (premium), `FX_DAILY`,
  /// `FX_WEEKLY` or `FX_MONTHLY`.
  ///
  /// ```swift
  /// let daily = try await api.forexTimeSeries(from: "EUR", to: "USD", period: .daily(outputSize: .full))
  /// ```
  ///
  /// - Parameters:
  ///   - from: Source currency code, for example `EUR`.
  ///   - to: Destination currency code, for example `USD`.
  ///   - period: Which series, with its options.
  /// - Returns: The series, latest bar first.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  public func forexTimeSeries(from: String, to: String, period: ForexPeriod) async throws -> ForexTimeSeries {
    try await object(for: ForexTimeSeriesRequest(from: from, to: to, period: period))
  }

  /// Fetches prices and volume of a digital currency in a market currency: `CRYPTO_INTRADAY` (premium) or
  /// `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`.
  ///
  /// ```swift
  /// let weekly = try await api.cryptoTimeSeries(symbol: "BTC", market: "EUR", period: .weekly)
  /// ```
  ///
  /// - Parameters:
  ///   - symbol: Digital currency code, for example `BTC`.
  ///   - market: Market currency code, for example `EUR`.
  ///   - period: Which series, with its options.
  /// - Returns: The series, latest bar first.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  public func cryptoTimeSeries(symbol: String, market: String, period: CryptoPeriod) async throws -> CryptoTimeSeries {
    try await object(for: CryptoTimeSeriesRequest(symbol: symbol, market: market, period: period))
  }

  /// Fetches every member of the US Congress Alpha Vantage tracks, with their terms. Use a bioguide ID from here
  /// with ``congressTrades(symbol:bioguideID:)``.
  ///
  /// - Returns: The politicians, in the order sent.
  /// - Throws: `AlphaVantageError` for an error notice, or network, HTTP or decoding errors.
  public func politicianMetadata() async throws -> [Politician] {
    try await object(for: PoliticianMetadataRequest())
  }

  /// Fetches every index symbol ``indexData(symbol:interval:)`` supports, with its long-form name.
  ///
  /// - Returns: Index symbol to name. Names are exactly as Alpha Vantage sends them; no order is implied.
  /// - Throws: Network, HTTP or decoding errors.
  public func indexCatalog() async throws -> [MarketIndex: String] {
    try await object(for: IndexCatalogRequest())
  }

  /// Fetches daily, weekly or monthly OHLC history for a market index. Premium.
  ///
  /// - Parameters:
  ///   - symbol: The index, for example `.dji` or `.spx`.
  ///   - interval: Time between data points.
  /// - Returns: The index time series, most recent first.
  /// - Throws: Network, HTTP or decoding errors.
  public func indexData(symbol: MarketIndex, interval: IndexInterval) async throws -> IndexTimeSeries {
    try await object(for: IndexDataRequest(symbol: symbol, interval: interval))
  }

  /// Fetches top-of-book bid and ask for up to 100 US-traded symbols, including extended hours. Premium.
  ///
  /// - Parameter symbols: 1 to 100 symbols, for example `["MSFT", "AAPL", "IBM"]`.
  /// - Returns: One bid/ask quote per symbol Alpha Vantage returned.
  /// - Throws: `AlphaVantageError.invalid` for an empty or over-long symbol list, or network, HTTP or
  ///   decoding errors.
  public func realtimeBulkBidAsk(symbols: [String]) async throws -> [RealtimeBidAsk] {
    try await object(for: RealtimeBulkBidAskRequest(symbols: symbols))
  }

  /// Fetches daily OHLCV with adjusted close and split/dividend events. Premium.
  ///
  /// - Parameters:
  ///   - symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  ///   - outputSize: `.compact` (latest 100 points, the default) or `.full` (25+ years). Left `nil`, it is not sent.
  ///   - entitlement: `.realtime` or `.delayed` data during the US trading day. Left `nil`, historical data.
  /// - Returns: The decoded daily adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  public func timeSeriesDailyAdjusted(symbol: String, outputSize: OutputSize? = nil,
                                      entitlement: Entitlement? = nil) async throws -> TimeSeriesDailyAdjusted
  {
    try await object(for: TimeSeriesDailyAdjustedRequest(symbol: symbol, outputSize: outputSize, entitlement: entitlement))
  }

  public func timeSeriesWeekly(symbol: String) async throws -> TimeSeriesWeekly {
    try await object(for: TimeSeriesWeeklyRequest(symbol: symbol))
  }

  /// Fetches weekly OHLCV with adjusted close and weekly dividends, covering 25+ years.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Returns: The decoded weekly adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  public func timeSeriesWeeklyAdjusted(symbol: String) async throws -> TimeSeriesWeeklyAdjusted {
    try await object(for: TimeSeriesWeeklyAdjustedRequest(symbol: symbol))
  }

  public func timeSeriesMonthly(symbol: String) async throws -> TimeSeriesMonthly {
    try await object(for: TimeSeriesMonthlyRequest(symbol: symbol))
  }

  /// Fetches monthly OHLCV with adjusted close and monthly dividends, covering 25+ years.
  ///
  /// - Parameter symbol: Equity symbol, for example `IBM` or `TSCO.LON`.
  /// - Returns: The decoded monthly adjusted time series.
  /// - Throws: Network, HTTP or decoding errors.
  public func timeSeriesMonthlyAdjusted(symbol: String) async throws -> TimeSeriesMonthlyAdjusted {
    try await object(for: TimeSeriesMonthlyAdjustedRequest(symbol: symbol))
  }

  public func symbolSearch(query: String) async throws -> [SearchSymbol] {
    try await object(for: SymbolSearchRequest(query: query))
  }

  public func globalMarketStatus() async throws -> [GlobalMarketStatus.Market] {
    try await object(for: GlobalMarketStatusRequest()).markets
  }

  /// Fetches the top 20 gainers, losers and most actively traded tickers in the US market.
  ///
  /// - Parameter entitlement: `.realtime` or `.delayed` data during the US trading day (premium). Left `nil`,
  ///   end-of-day data.
  /// - Returns: The three lists.
  /// - Throws: Network, HTTP or decoding errors.
  public func topGainersLosers(entitlement: Entitlement? = nil) async throws -> TopGainersLosers {
    try await object(for: TopGainersLosersRequest(entitlement: entitlement))
  }
}
