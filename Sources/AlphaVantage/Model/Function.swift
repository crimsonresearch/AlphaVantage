//
//  Function.swift
//
//  Created by Waqar Malik on 11/16/23.
//

import Foundation

/// An Alpha Vantage API function, the `function` query parameter: for example `TIME_SERIES_DAILY` or `SMA`.
///
/// A struct rather than an enum, so supporting a new endpoint adds a constant without breaking code that uses this
/// type. ``allCases`` lists the functions this version of the library implements.
public struct Function: RawRepresentable, Hashable, Sendable, Codable {
  /// The value sent as `function`, for example `TIME_SERIES_DAILY`.
  public let rawValue: String

  /// Creates a function from its query value.
  ///
  /// - Parameter rawValue: The value sent as `function`, for example `TIME_SERIES_DAILY`.
  public init(rawValue: String) {
    self.rawValue = rawValue
  }

  /// Decodes the query value.
  ///
  /// - Throws: `DecodingError` if the value isn't a string.
  public init(from decoder: any Decoder) throws {
    try self.init(rawValue: decoder.singleValueContainer().decode(String.self))
  }

  /// Encodes the query value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(rawValue)
  }

  public static let timeSeriesIntraday = Function(rawValue: "TIME_SERIES_INTRADAY")
  public static let timeSeriesDaily = Function(rawValue: "TIME_SERIES_DAILY")
  public static let timeSeriesDailyAdjusted = Function(rawValue: "TIME_SERIES_DAILY_ADJUSTED")
  public static let timeSeriesWeekly = Function(rawValue: "TIME_SERIES_WEEKLY")
  public static let timeSeriesWeeklyAdjusted = Function(rawValue: "TIME_SERIES_WEEKLY_ADJUSTED")
  public static let timeSeriesMonthly = Function(rawValue: "TIME_SERIES_MONTHLY")
  public static let timeSeriesMonthlyAdjusted = Function(rawValue: "TIME_SERIES_MONTHLY_ADJUSTED")
  public static let quote = Function(rawValue: "GLOBAL_QUOTE")
  public static let realtimeBulkQuotes = Function(rawValue: "REALTIME_BULK_QUOTES")
  public static let realtimeBulkBidAskPrices = Function(rawValue: "REALTIME_BULK_BID_ASK_PRICES")
  public static let indexData = Function(rawValue: "INDEX_DATA")
  public static let indexCatalog = Function(rawValue: "INDEX_CATALOG")
  public static let realtimeOptions = Function(rawValue: "REALTIME_OPTIONS")
  public static let realtimePutCallRatio = Function(rawValue: "REALTIME_PUT_CALL_RATIO")
  public static let realtimeVolumeOpenInterestRatio = Function(rawValue: "REALTIME_VOLUME_OPEN_INTEREST_RATIO")
  public static let historicalOptions = Function(rawValue: "HISTORICAL_OPTIONS")
  public static let historicalPutCallRatio = Function(rawValue: "HISTORICAL_PUT_CALL_RATIO")
  public static let historicalVolumeOpenInterestRatio = Function(rawValue: "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO")
  public static let earningsCallTranscript = Function(rawValue: "EARNINGS_CALL_TRANSCRIPT")
  public static let insiderTransactions = Function(rawValue: "INSIDER_TRANSACTIONS")
  public static let congressTrades = Function(rawValue: "CONGRESS_TRADES")
  public static let institutionalHoldings = Function(rawValue: "INSTITUTIONAL_HOLDINGS")
  public static let analyticsFixedWindow = Function(rawValue: "ANALYTICS_FIXED_WINDOW")
  public static let analyticsSlidingWindow = Function(rawValue: "ANALYTICS_SLIDING_WINDOW")
  public static let companyOverview = Function(rawValue: "OVERVIEW")
  public static let companyLogo = Function(rawValue: "COMPANY_LOGO")
  public static let etfProfile = Function(rawValue: "ETF_PROFILE")
  public static let dividends = Function(rawValue: "DIVIDENDS")
  public static let splits = Function(rawValue: "SPLITS")
  public static let incomeStatement = Function(rawValue: "INCOME_STATEMENT")
  public static let balanceSheet = Function(rawValue: "BALANCE_SHEET")
  public static let cashFlow = Function(rawValue: "CASH_FLOW")
  public static let sharesOutstanding = Function(rawValue: "SHARES_OUTSTANDING")
  public static let earnings = Function(rawValue: "EARNINGS")
  public static let earningsEstimates = Function(rawValue: "EARNINGS_ESTIMATES")
  public static let listingStatus = Function(rawValue: "LISTING_STATUS")
  public static let earningsCalendar = Function(rawValue: "EARNINGS_CALENDAR")
  public static let ipoCalendar = Function(rawValue: "IPO_CALENDAR")
  public static let wti = Function(rawValue: "WTI")
  public static let brent = Function(rawValue: "BRENT")
  public static let naturalGas = Function(rawValue: "NATURAL_GAS")
  public static let copper = Function(rawValue: "COPPER")
  public static let aluminum = Function(rawValue: "ALUMINUM")
  public static let wheat = Function(rawValue: "WHEAT")
  public static let corn = Function(rawValue: "CORN")
  public static let cotton = Function(rawValue: "COTTON")
  public static let sugar = Function(rawValue: "SUGAR")
  public static let coffee = Function(rawValue: "COFFEE")
  public static let allCommodities = Function(rawValue: "ALL_COMMODITIES")
  public static let goldSilverSpot = Function(rawValue: "GOLD_SILVER_SPOT")
  public static let goldSilverHistory = Function(rawValue: "GOLD_SILVER_HISTORY")
  public static let realGDP = Function(rawValue: "REAL_GDP")
  public static let realGDPPerCapita = Function(rawValue: "REAL_GDP_PER_CAPITA")
  public static let treasuryYield = Function(rawValue: "TREASURY_YIELD")
  public static let federalFundsRate = Function(rawValue: "FEDERAL_FUNDS_RATE")
  public static let cpi = Function(rawValue: "CPI")
  public static let inflation = Function(rawValue: "INFLATION")
  public static let retailSales = Function(rawValue: "RETAIL_SALES")
  public static let durables = Function(rawValue: "DURABLES")
  public static let unemployment = Function(rawValue: "UNEMPLOYMENT")
  public static let nonfarmPayroll = Function(rawValue: "NONFARM_PAYROLL")
  public static let sma = Function(rawValue: "SMA")
  public static let ema = Function(rawValue: "EMA")
  public static let wma = Function(rawValue: "WMA")
  public static let dema = Function(rawValue: "DEMA")
  public static let tema = Function(rawValue: "TEMA")
  public static let trima = Function(rawValue: "TRIMA")
  public static let kama = Function(rawValue: "KAMA")
  public static let mama = Function(rawValue: "MAMA")
  public static let vwap = Function(rawValue: "VWAP")
  public static let t3 = Function(rawValue: "T3")
  public static let macd = Function(rawValue: "MACD")
  public static let macdext = Function(rawValue: "MACDEXT")
  public static let stoch = Function(rawValue: "STOCH")
  public static let stochf = Function(rawValue: "STOCHF")
  public static let rsi = Function(rawValue: "RSI")
  public static let stochrsi = Function(rawValue: "STOCHRSI")
  public static let willr = Function(rawValue: "WILLR")
  public static let adx = Function(rawValue: "ADX")
  public static let adxr = Function(rawValue: "ADXR")
  public static let apo = Function(rawValue: "APO")
  public static let ppo = Function(rawValue: "PPO")
  public static let mom = Function(rawValue: "MOM")
  public static let bop = Function(rawValue: "BOP")
  public static let cci = Function(rawValue: "CCI")
  public static let cmo = Function(rawValue: "CMO")
  public static let roc = Function(rawValue: "ROC")
  public static let rocr = Function(rawValue: "ROCR")
  public static let aroon = Function(rawValue: "AROON")
  public static let aroonosc = Function(rawValue: "AROONOSC")
  public static let mfi = Function(rawValue: "MFI")
  public static let trix = Function(rawValue: "TRIX")
  public static let ultosc = Function(rawValue: "ULTOSC")
  public static let dx = Function(rawValue: "DX")
  public static let minusDI = Function(rawValue: "MINUS_DI")
  public static let plusDI = Function(rawValue: "PLUS_DI")
  public static let minusDM = Function(rawValue: "MINUS_DM")
  public static let plusDM = Function(rawValue: "PLUS_DM")
  public static let bbands = Function(rawValue: "BBANDS")
  public static let midpoint = Function(rawValue: "MIDPOINT")
  public static let midprice = Function(rawValue: "MIDPRICE")
  public static let sar = Function(rawValue: "SAR")
  public static let trange = Function(rawValue: "TRANGE")
  public static let atr = Function(rawValue: "ATR")
  public static let natr = Function(rawValue: "NATR")
  public static let ad = Function(rawValue: "AD")
  public static let adosc = Function(rawValue: "ADOSC")
  public static let obv = Function(rawValue: "OBV")
  public static let htTrendline = Function(rawValue: "HT_TRENDLINE")
  public static let htSine = Function(rawValue: "HT_SINE")
  public static let htTrendmode = Function(rawValue: "HT_TRENDMODE")
  public static let htDCPeriod = Function(rawValue: "HT_DCPERIOD")
  public static let htDCPhase = Function(rawValue: "HT_DCPHASE")
  public static let htPhasor = Function(rawValue: "HT_PHASOR")
  public static let politicianMetadata = Function(rawValue: "POLITICIAN_METADATA")
  public static let currencyExchangeRate = Function(rawValue: "CURRENCY_EXCHANGE_RATE")
  public static let fxIntraday = Function(rawValue: "FX_INTRADAY")
  public static let fxDaily = Function(rawValue: "FX_DAILY")
  public static let fxWeekly = Function(rawValue: "FX_WEEKLY")
  public static let fxMonthly = Function(rawValue: "FX_MONTHLY")
  public static let cryptoIntraday = Function(rawValue: "CRYPTO_INTRADAY")
  public static let digitalCurrencyDaily = Function(rawValue: "DIGITAL_CURRENCY_DAILY")
  public static let digitalCurrencyWeekly = Function(rawValue: "DIGITAL_CURRENCY_WEEKLY")
  public static let digitalCurrencyMonthly = Function(rawValue: "DIGITAL_CURRENCY_MONTHLY")
  public static let search = Function(rawValue: "SYMBOL_SEARCH")
  public static let marketStatus = Function(rawValue: "MARKET_STATUS")
  public static let newsSentiment = Function(rawValue: "NEWS_SENTIMENT")
  public static let topGainersLosers = Function(rawValue: "TOP_GAINERS_LOSERS")

  /// Every function this version of the library implements.
  public static let allCases: [Function] = [
    .timeSeriesIntraday,
    .timeSeriesDaily,
    .timeSeriesDailyAdjusted,
    .timeSeriesWeekly,
    .timeSeriesWeeklyAdjusted,
    .timeSeriesMonthly,
    .timeSeriesMonthlyAdjusted,
    .quote,
    .realtimeBulkQuotes,
    .realtimeBulkBidAskPrices,
    .indexData,
    .indexCatalog,
    .realtimeOptions,
    .realtimePutCallRatio,
    .realtimeVolumeOpenInterestRatio,
    .historicalOptions,
    .historicalPutCallRatio,
    .historicalVolumeOpenInterestRatio,
    .earningsCallTranscript,
    .insiderTransactions,
    .congressTrades,
    .institutionalHoldings,
    .analyticsFixedWindow,
    .analyticsSlidingWindow,
    .companyOverview,
    .companyLogo,
    .etfProfile,
    .dividends,
    .splits,
    .incomeStatement,
    .balanceSheet,
    .cashFlow,
    .sharesOutstanding,
    .earnings,
    .earningsEstimates,
    .listingStatus,
    .earningsCalendar,
    .ipoCalendar,
    .wti,
    .brent,
    .naturalGas,
    .copper,
    .aluminum,
    .wheat,
    .corn,
    .cotton,
    .sugar,
    .coffee,
    .allCommodities,
    .goldSilverSpot,
    .goldSilverHistory,
    .realGDP,
    .realGDPPerCapita,
    .treasuryYield,
    .federalFundsRate,
    .cpi,
    .inflation,
    .retailSales,
    .durables,
    .unemployment,
    .nonfarmPayroll,
    .sma,
    .ema,
    .wma,
    .dema,
    .tema,
    .trima,
    .kama,
    .mama,
    .vwap,
    .t3,
    .macd,
    .macdext,
    .stoch,
    .stochf,
    .rsi,
    .stochrsi,
    .willr,
    .adx,
    .adxr,
    .apo,
    .ppo,
    .mom,
    .bop,
    .cci,
    .cmo,
    .roc,
    .rocr,
    .aroon,
    .aroonosc,
    .mfi,
    .trix,
    .ultosc,
    .dx,
    .minusDI,
    .plusDI,
    .minusDM,
    .plusDM,
    .bbands,
    .midpoint,
    .midprice,
    .sar,
    .trange,
    .atr,
    .natr,
    .ad,
    .adosc,
    .obv,
    .htTrendline,
    .htSine,
    .htTrendmode,
    .htDCPeriod,
    .htDCPhase,
    .htPhasor,
    .politicianMetadata,
    .currencyExchangeRate,
    .fxIntraday,
    .fxDaily,
    .fxWeekly,
    .fxMonthly,
    .cryptoIntraday,
    .digitalCurrencyDaily,
    .digitalCurrencyWeekly,
    .digitalCurrencyMonthly,
    .search,
    .marketStatus,
    .newsSentiment,
    .topGainersLosers,
  ]
}

extension Function: CustomStringConvertible {
  /// The function's display name, for example "Daily time series"; the query value for a function the library
  /// doesn't know.
  public var description: String {
    switch rawValue {
    case "TIME_SERIES_INTRADAY": String(localized: "function_intraday_time_series", bundle: .module)
    case "TIME_SERIES_DAILY": String(localized: "function_daily_time_series", bundle: .module)
    case "TIME_SERIES_DAILY_ADJUSTED": String(localized: "function_daily_adjusted_time_series", bundle: .module)
    case "TIME_SERIES_WEEKLY": String(localized: "function_weekly_time_series", bundle: .module)
    case "TIME_SERIES_WEEKLY_ADJUSTED": String(localized: "function_weekly_adjusted_time_series", bundle: .module)
    case "TIME_SERIES_MONTHLY": String(localized: "function_monthly_time_series", bundle: .module)
    case "TIME_SERIES_MONTHLY_ADJUSTED": String(localized: "function_monthly_adjusted_time_series", bundle: .module)
    case "GLOBAL_QUOTE": String(localized: "function_quote", bundle: .module)
    case "REALTIME_BULK_QUOTES": String(localized: "function_realtime_bulk_quotes", bundle: .module)
    case "REALTIME_BULK_BID_ASK_PRICES": String(localized: "function_realtime_bulk_bid_ask_prices", bundle: .module)
    case "INDEX_DATA": String(localized: "function_index_data", bundle: .module)
    case "INDEX_CATALOG": String(localized: "function_index_catalog", bundle: .module)
    case "REALTIME_OPTIONS": String(localized: "function_realtime_options", bundle: .module)
    case "REALTIME_PUT_CALL_RATIO": String(localized: "function_realtime_put_call_ratio", bundle: .module)
    case "REALTIME_VOLUME_OPEN_INTEREST_RATIO": String(localized: "function_realtime_volume_open_interest_ratio", bundle: .module)
    case "HISTORICAL_OPTIONS": String(localized: "function_historical_options", bundle: .module)
    case "HISTORICAL_PUT_CALL_RATIO": String(localized: "function_historical_put_call_ratio", bundle: .module)
    case "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO": String(localized: "function_historical_volume_open_interest_ratio", bundle: .module)
    case "EARNINGS_CALL_TRANSCRIPT": String(localized: "function_earnings_call_transcript", bundle: .module)
    case "INSIDER_TRANSACTIONS": String(localized: "function_insider_transactions", bundle: .module)
    case "CONGRESS_TRADES": String(localized: "function_congress_trades", bundle: .module)
    case "INSTITUTIONAL_HOLDINGS": String(localized: "function_institutional_holdings", bundle: .module)
    case "ANALYTICS_FIXED_WINDOW": String(localized: "function_analytics_fixed_window", bundle: .module)
    case "ANALYTICS_SLIDING_WINDOW": String(localized: "function_analytics_sliding_window", bundle: .module)
    case "OVERVIEW": String(localized: "function_company_overview", bundle: .module)
    case "COMPANY_LOGO": String(localized: "function_company_logo", bundle: .module)
    case "ETF_PROFILE": String(localized: "function_etf_profile", bundle: .module)
    case "DIVIDENDS": String(localized: "function_dividends", bundle: .module)
    case "SPLITS": String(localized: "function_splits", bundle: .module)
    case "INCOME_STATEMENT": String(localized: "function_income_statement", bundle: .module)
    case "BALANCE_SHEET": String(localized: "function_balance_sheet", bundle: .module)
    case "CASH_FLOW": String(localized: "function_cash_flow", bundle: .module)
    case "SHARES_OUTSTANDING": String(localized: "function_shares_outstanding", bundle: .module)
    case "EARNINGS": String(localized: "function_earnings", bundle: .module)
    case "EARNINGS_ESTIMATES": String(localized: "function_earnings_estimates", bundle: .module)
    case "LISTING_STATUS": String(localized: "function_listing_status", bundle: .module)
    case "EARNINGS_CALENDAR": String(localized: "function_earnings_calendar", bundle: .module)
    case "IPO_CALENDAR": String(localized: "function_ipo_calendar", bundle: .module)
    case "WTI": String(localized: "function_wti", bundle: .module)
    case "BRENT": String(localized: "function_brent", bundle: .module)
    case "NATURAL_GAS": String(localized: "function_natural_gas", bundle: .module)
    case "COPPER": String(localized: "function_copper", bundle: .module)
    case "ALUMINUM": String(localized: "function_aluminum", bundle: .module)
    case "WHEAT": String(localized: "function_wheat", bundle: .module)
    case "CORN": String(localized: "function_corn", bundle: .module)
    case "COTTON": String(localized: "function_cotton", bundle: .module)
    case "SUGAR": String(localized: "function_sugar", bundle: .module)
    case "COFFEE": String(localized: "function_coffee", bundle: .module)
    case "ALL_COMMODITIES": String(localized: "function_all_commodities", bundle: .module)
    case "GOLD_SILVER_SPOT": String(localized: "function_gold_silver_spot", bundle: .module)
    case "GOLD_SILVER_HISTORY": String(localized: "function_gold_silver_history", bundle: .module)
    case "REAL_GDP": String(localized: "function_real_gdp", bundle: .module)
    case "REAL_GDP_PER_CAPITA": String(localized: "function_real_gdp_per_capita", bundle: .module)
    case "TREASURY_YIELD": String(localized: "function_treasury_yield", bundle: .module)
    case "FEDERAL_FUNDS_RATE": String(localized: "function_federal_funds_rate", bundle: .module)
    case "CPI": String(localized: "function_cpi", bundle: .module)
    case "INFLATION": String(localized: "function_inflation", bundle: .module)
    case "RETAIL_SALES": String(localized: "function_retail_sales", bundle: .module)
    case "DURABLES": String(localized: "function_durables", bundle: .module)
    case "UNEMPLOYMENT": String(localized: "function_unemployment", bundle: .module)
    case "NONFARM_PAYROLL": String(localized: "function_nonfarm_payroll", bundle: .module)
    case "SMA": String(localized: "function_sma", bundle: .module)
    case "EMA": String(localized: "function_ema", bundle: .module)
    case "WMA": String(localized: "function_wma", bundle: .module)
    case "DEMA": String(localized: "function_dema", bundle: .module)
    case "TEMA": String(localized: "function_tema", bundle: .module)
    case "TRIMA": String(localized: "function_trima", bundle: .module)
    case "KAMA": String(localized: "function_kama", bundle: .module)
    case "MAMA": String(localized: "function_mama", bundle: .module)
    case "VWAP": String(localized: "function_vwap", bundle: .module)
    case "T3": String(localized: "function_t3", bundle: .module)
    case "MACD": String(localized: "function_macd", bundle: .module)
    case "MACDEXT": String(localized: "function_macdext", bundle: .module)
    case "STOCH": String(localized: "function_stoch", bundle: .module)
    case "STOCHF": String(localized: "function_stochf", bundle: .module)
    case "RSI": String(localized: "function_rsi", bundle: .module)
    case "STOCHRSI": String(localized: "function_stochrsi", bundle: .module)
    case "WILLR": String(localized: "function_willr", bundle: .module)
    case "ADX": String(localized: "function_adx", bundle: .module)
    case "ADXR": String(localized: "function_adxr", bundle: .module)
    case "APO": String(localized: "function_apo", bundle: .module)
    case "PPO": String(localized: "function_ppo", bundle: .module)
    case "MOM": String(localized: "function_mom", bundle: .module)
    case "BOP": String(localized: "function_bop", bundle: .module)
    case "CCI": String(localized: "function_cci", bundle: .module)
    case "CMO": String(localized: "function_cmo", bundle: .module)
    case "ROC": String(localized: "function_roc", bundle: .module)
    case "ROCR": String(localized: "function_rocr", bundle: .module)
    case "AROON": String(localized: "function_aroon", bundle: .module)
    case "AROONOSC": String(localized: "function_aroonosc", bundle: .module)
    case "MFI": String(localized: "function_mfi", bundle: .module)
    case "TRIX": String(localized: "function_trix", bundle: .module)
    case "ULTOSC": String(localized: "function_ultosc", bundle: .module)
    case "DX": String(localized: "function_dx", bundle: .module)
    case "MINUS_DI": String(localized: "function_minus_di", bundle: .module)
    case "PLUS_DI": String(localized: "function_plus_di", bundle: .module)
    case "MINUS_DM": String(localized: "function_minus_dm", bundle: .module)
    case "PLUS_DM": String(localized: "function_plus_dm", bundle: .module)
    case "BBANDS": String(localized: "function_bbands", bundle: .module)
    case "MIDPOINT": String(localized: "function_midpoint", bundle: .module)
    case "MIDPRICE": String(localized: "function_midprice", bundle: .module)
    case "SAR": String(localized: "function_sar", bundle: .module)
    case "TRANGE": String(localized: "function_trange", bundle: .module)
    case "ATR": String(localized: "function_atr", bundle: .module)
    case "NATR": String(localized: "function_natr", bundle: .module)
    case "AD": String(localized: "function_ad", bundle: .module)
    case "ADOSC": String(localized: "function_adosc", bundle: .module)
    case "OBV": String(localized: "function_obv", bundle: .module)
    case "HT_TRENDLINE": String(localized: "function_ht_trendline", bundle: .module)
    case "HT_SINE": String(localized: "function_ht_sine", bundle: .module)
    case "HT_TRENDMODE": String(localized: "function_ht_trendmode", bundle: .module)
    case "HT_DCPERIOD": String(localized: "function_ht_dcperiod", bundle: .module)
    case "HT_DCPHASE": String(localized: "function_ht_dcphase", bundle: .module)
    case "HT_PHASOR": String(localized: "function_ht_phasor", bundle: .module)
    case "POLITICIAN_METADATA": String(localized: "function_politician_metadata", bundle: .module)
    case "CURRENCY_EXCHANGE_RATE": String(localized: "function_currency_exchange_rate", bundle: .module)
    case "FX_INTRADAY": String(localized: "function_fx_intraday", bundle: .module)
    case "FX_DAILY": String(localized: "function_fx_daily", bundle: .module)
    case "FX_WEEKLY": String(localized: "function_fx_weekly", bundle: .module)
    case "FX_MONTHLY": String(localized: "function_fx_monthly", bundle: .module)
    case "CRYPTO_INTRADAY": String(localized: "function_crypto_intraday", bundle: .module)
    case "DIGITAL_CURRENCY_DAILY": String(localized: "function_digital_currency_daily", bundle: .module)
    case "DIGITAL_CURRENCY_WEEKLY": String(localized: "function_digital_currency_weekly", bundle: .module)
    case "DIGITAL_CURRENCY_MONTHLY": String(localized: "function_digital_currency_monthly", bundle: .module)
    case "SYMBOL_SEARCH": String(localized: "function_search", bundle: .module)
    case "MARKET_STATUS": String(localized: "function_market_status", bundle: .module)
    case "NEWS_SENTIMENT": String(localized: "function_news_sentiment", bundle: .module)
    case "TOP_GAINERS_LOSERS": String(localized: "function_top_gainers_losers", bundle: .module)
    default: rawValue
    }
  }
}

extension Function: CustomDebugStringConvertible {
  public var debugDescription: String {
    rawValue
  }
}
