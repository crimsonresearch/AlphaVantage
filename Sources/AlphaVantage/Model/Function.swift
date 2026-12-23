//
//  Function.swift
//
//  Created by Waqar Malik on 11/16/23.
//

import Foundation

public enum Function: String, Hashable, CaseIterable, Sendable, Codable {
  case timeSeriesIntraday = "TIME_SERIES_INTRADAY"
  case timeSeriesDaily = "TIME_SERIES_DAILY"
  case timeSeriesDailyAdjusted = "TIME_SERIES_DAILY_ADJUSTED"
  case timeSeriesWeekly = "TIME_SERIES_WEEKLY"
  case timeSeriesWeeklyAdjusted = "TIME_SERIES_WEEKLY_ADJUSTED"
  case timeSeriesMonthly = "TIME_SERIES_MONTHLY"
  case timeSeriesMonthlyAdjusted = "TIME_SERIES_MONTHLY_ADJUSTED"
  case quote = "GLOBAL_QUOTE"
  case realtimeBulkQuotes = "REALTIME_BULK_QUOTES"
  case realtimeBulkBidAskPrices = "REALTIME_BULK_BID_ASK_PRICES"
  case indexData = "INDEX_DATA"
  case indexCatalog = "INDEX_CATALOG"
  case realtimeOptions = "REALTIME_OPTIONS"
  case realtimePutCallRatio = "REALTIME_PUT_CALL_RATIO"
  case realtimeVolumeOpenInterestRatio = "REALTIME_VOLUME_OPEN_INTEREST_RATIO"
  case historicalOptions = "HISTORICAL_OPTIONS"
  case historicalPutCallRatio = "HISTORICAL_PUT_CALL_RATIO"
  case historicalVolumeOpenInterestRatio = "HISTORICAL_VOLUME_OPEN_INTEREST_RATIO"
  case earningsCallTranscript = "EARNINGS_CALL_TRANSCRIPT"
  case insiderTransactions = "INSIDER_TRANSACTIONS"
  case congressTrades = "CONGRESS_TRADES"
  case institutionalHoldings = "INSTITUTIONAL_HOLDINGS"
  case analyticsFixedWindow = "ANALYTICS_FIXED_WINDOW"
  case analyticsSlidingWindow = "ANALYTICS_SLIDING_WINDOW"
  case companyOverview = "OVERVIEW"
  case companyLogo = "COMPANY_LOGO"
  case etfProfile = "ETF_PROFILE"
  case dividends = "DIVIDENDS"
  case splits = "SPLITS"
  case incomeStatement = "INCOME_STATEMENT"
  case balanceSheet = "BALANCE_SHEET"
  case cashFlow = "CASH_FLOW"
  case sharesOutstanding = "SHARES_OUTSTANDING"
  case earnings = "EARNINGS"
  case earningsEstimates = "EARNINGS_ESTIMATES"
  case listingStatus = "LISTING_STATUS"
  case earningsCalendar = "EARNINGS_CALENDAR"
  case ipoCalendar = "IPO_CALENDAR"
  case wti = "WTI"
  case brent = "BRENT"
  case naturalGas = "NATURAL_GAS"
  case copper = "COPPER"
  case aluminum = "ALUMINUM"
  case wheat = "WHEAT"
  case corn = "CORN"
  case cotton = "COTTON"
  case sugar = "SUGAR"
  case coffee = "COFFEE"
  case allCommodities = "ALL_COMMODITIES"
  case goldSilverSpot = "GOLD_SILVER_SPOT"
  case goldSilverHistory = "GOLD_SILVER_HISTORY"
  case realGDP = "REAL_GDP"
  case realGDPPerCapita = "REAL_GDP_PER_CAPITA"
  case treasuryYield = "TREASURY_YIELD"
  case federalFundsRate = "FEDERAL_FUNDS_RATE"
  case cpi = "CPI"
  case inflation = "INFLATION"
  case retailSales = "RETAIL_SALES"
  case durables = "DURABLES"
  case unemployment = "UNEMPLOYMENT"
  case nonfarmPayroll = "NONFARM_PAYROLL"
  case sma = "SMA"
  case ema = "EMA"
  case wma = "WMA"
  case dema = "DEMA"
  case tema = "TEMA"
  case trima = "TRIMA"
  case kama = "KAMA"
  case mama = "MAMA"
  case vwap = "VWAP"
  case t3 = "T3"
  case macd = "MACD"
  case macdext = "MACDEXT"
  case stoch = "STOCH"
  case stochf = "STOCHF"
  case rsi = "RSI"
  case stochrsi = "STOCHRSI"
  case willr = "WILLR"
  case adx = "ADX"
  case adxr = "ADXR"
  case apo = "APO"
  case ppo = "PPO"
  case mom = "MOM"
  case bop = "BOP"
  case cci = "CCI"
  case cmo = "CMO"
  case roc = "ROC"
  case rocr = "ROCR"
  case aroon = "AROON"
  case aroonosc = "AROONOSC"
  case mfi = "MFI"
  case trix = "TRIX"
  case ultosc = "ULTOSC"
  case dx = "DX"
  case minusDI = "MINUS_DI"
  case plusDI = "PLUS_DI"
  case minusDM = "MINUS_DM"
  case plusDM = "PLUS_DM"
  case bbands = "BBANDS"
  case midpoint = "MIDPOINT"
  case midprice = "MIDPRICE"
  case sar = "SAR"
  case trange = "TRANGE"
  case atr = "ATR"
  case natr = "NATR"
  case ad = "AD"
  case adosc = "ADOSC"
  case obv = "OBV"
  case htTrendline = "HT_TRENDLINE"
  case htSine = "HT_SINE"
  case htTrendmode = "HT_TRENDMODE"
  case htDCPeriod = "HT_DCPERIOD"
  case htDCPhase = "HT_DCPHASE"
  case htPhasor = "HT_PHASOR"
  case politicianMetadata = "POLITICIAN_METADATA"
  case currencyExchangeRate = "CURRENCY_EXCHANGE_RATE"
  case fxIntraday = "FX_INTRADAY"
  case fxDaily = "FX_DAILY"
  case fxWeekly = "FX_WEEKLY"
  case fxMonthly = "FX_MONTHLY"
  case cryptoIntraday = "CRYPTO_INTRADAY"
  case digitalCurrencyDaily = "DIGITAL_CURRENCY_DAILY"
  case digitalCurrencyWeekly = "DIGITAL_CURRENCY_WEEKLY"
  case digitalCurrencyMonthly = "DIGITAL_CURRENCY_MONTHLY"
  case search = "SYMBOL_SEARCH"
  case marketStatus = "MARKET_STATUS"
  case newsSentiment = "NEWS_SENTIMENT"
  case topGainersLosers = "TOP_GAINERS_LOSERS"
}

extension Function: CustomStringConvertible {
  public var description: String {
    switch self {
    case .timeSeriesIntraday:
      String(localized: "function_intraday_time_series", bundle: .module)
    case .timeSeriesDaily:
      String(localized: "function_daily_time_series", bundle: .module)
    case .timeSeriesDailyAdjusted:
      String(localized: "function_daily_adjusted_time_series", bundle: .module)
    case .timeSeriesWeekly:
      String(localized: "function_weekly_time_series", bundle: .module)
    case .timeSeriesWeeklyAdjusted:
      String(localized: "function_weekly_adjusted_time_series", bundle: .module)
    case .timeSeriesMonthly:
      String(localized: "function_monthly_time_series", bundle: .module)
    case .timeSeriesMonthlyAdjusted:
      String(localized: "function_monthly_adjusted_time_series", bundle: .module)
    case .quote:
      String(localized: "function_quote", bundle: .module)
    case .realtimeBulkQuotes:
      String(localized: "function_realtime_bulk_quotes", bundle: .module)
    case .realtimeBulkBidAskPrices:
      String(localized: "function_realtime_bulk_bid_ask_prices", bundle: .module)
    case .indexData:
      String(localized: "function_index_data", bundle: .module)
    case .indexCatalog:
      String(localized: "function_index_catalog", bundle: .module)
    case .realtimeOptions:
      String(localized: "function_realtime_options", bundle: .module)
    case .realtimePutCallRatio:
      String(localized: "function_realtime_put_call_ratio", bundle: .module)
    case .realtimeVolumeOpenInterestRatio:
      String(localized: "function_realtime_volume_open_interest_ratio", bundle: .module)
    case .historicalOptions:
      String(localized: "function_historical_options", bundle: .module)
    case .historicalPutCallRatio:
      String(localized: "function_historical_put_call_ratio", bundle: .module)
    case .historicalVolumeOpenInterestRatio:
      String(localized: "function_historical_volume_open_interest_ratio", bundle: .module)
    case .earningsCallTranscript:
      String(localized: "function_earnings_call_transcript", bundle: .module)
    case .insiderTransactions:
      String(localized: "function_insider_transactions", bundle: .module)
    case .congressTrades:
      String(localized: "function_congress_trades", bundle: .module)
    case .institutionalHoldings:
      String(localized: "function_institutional_holdings", bundle: .module)
    case .analyticsFixedWindow:
      String(localized: "function_analytics_fixed_window", bundle: .module)
    case .analyticsSlidingWindow:
      String(localized: "function_analytics_sliding_window", bundle: .module)
    case .companyOverview:
      String(localized: "function_company_overview", bundle: .module)
    case .companyLogo:
      String(localized: "function_company_logo", bundle: .module)
    case .etfProfile:
      String(localized: "function_etf_profile", bundle: .module)
    case .dividends:
      String(localized: "function_dividends", bundle: .module)
    case .splits:
      String(localized: "function_splits", bundle: .module)
    case .incomeStatement:
      String(localized: "function_income_statement", bundle: .module)
    case .balanceSheet:
      String(localized: "function_balance_sheet", bundle: .module)
    case .cashFlow:
      String(localized: "function_cash_flow", bundle: .module)
    case .sharesOutstanding:
      String(localized: "function_shares_outstanding", bundle: .module)
    case .earnings:
      String(localized: "function_earnings", bundle: .module)
    case .earningsEstimates:
      String(localized: "function_earnings_estimates", bundle: .module)
    case .listingStatus:
      String(localized: "function_listing_status", bundle: .module)
    case .earningsCalendar:
      String(localized: "function_earnings_calendar", bundle: .module)
    case .ipoCalendar:
      String(localized: "function_ipo_calendar", bundle: .module)
    case .wti:
      String(localized: "function_wti", bundle: .module)
    case .brent:
      String(localized: "function_brent", bundle: .module)
    case .naturalGas:
      String(localized: "function_natural_gas", bundle: .module)
    case .copper:
      String(localized: "function_copper", bundle: .module)
    case .aluminum:
      String(localized: "function_aluminum", bundle: .module)
    case .wheat:
      String(localized: "function_wheat", bundle: .module)
    case .corn:
      String(localized: "function_corn", bundle: .module)
    case .cotton:
      String(localized: "function_cotton", bundle: .module)
    case .sugar:
      String(localized: "function_sugar", bundle: .module)
    case .coffee:
      String(localized: "function_coffee", bundle: .module)
    case .allCommodities:
      String(localized: "function_all_commodities", bundle: .module)
    case .goldSilverSpot:
      String(localized: "function_gold_silver_spot", bundle: .module)
    case .goldSilverHistory:
      String(localized: "function_gold_silver_history", bundle: .module)
    case .realGDP:
      String(localized: "function_real_gdp", bundle: .module)
    case .realGDPPerCapita:
      String(localized: "function_real_gdp_per_capita", bundle: .module)
    case .treasuryYield:
      String(localized: "function_treasury_yield", bundle: .module)
    case .federalFundsRate:
      String(localized: "function_federal_funds_rate", bundle: .module)
    case .cpi:
      String(localized: "function_cpi", bundle: .module)
    case .inflation:
      String(localized: "function_inflation", bundle: .module)
    case .retailSales:
      String(localized: "function_retail_sales", bundle: .module)
    case .durables:
      String(localized: "function_durables", bundle: .module)
    case .unemployment:
      String(localized: "function_unemployment", bundle: .module)
    case .nonfarmPayroll:
      String(localized: "function_nonfarm_payroll", bundle: .module)
    case .sma:
      String(localized: "function_sma", bundle: .module)
    case .ema:
      String(localized: "function_ema", bundle: .module)
    case .wma:
      String(localized: "function_wma", bundle: .module)
    case .dema:
      String(localized: "function_dema", bundle: .module)
    case .tema:
      String(localized: "function_tema", bundle: .module)
    case .trima:
      String(localized: "function_trima", bundle: .module)
    case .kama:
      String(localized: "function_kama", bundle: .module)
    case .mama:
      String(localized: "function_mama", bundle: .module)
    case .vwap:
      String(localized: "function_vwap", bundle: .module)
    case .t3:
      String(localized: "function_t3", bundle: .module)
    case .macd:
      String(localized: "function_macd", bundle: .module)
    case .macdext:
      String(localized: "function_macdext", bundle: .module)
    case .stoch:
      String(localized: "function_stoch", bundle: .module)
    case .stochf:
      String(localized: "function_stochf", bundle: .module)
    case .rsi:
      String(localized: "function_rsi", bundle: .module)
    case .stochrsi:
      String(localized: "function_stochrsi", bundle: .module)
    case .willr:
      String(localized: "function_willr", bundle: .module)
    case .adx:
      String(localized: "function_adx", bundle: .module)
    case .adxr:
      String(localized: "function_adxr", bundle: .module)
    case .apo:
      String(localized: "function_apo", bundle: .module)
    case .ppo:
      String(localized: "function_ppo", bundle: .module)
    case .mom:
      String(localized: "function_mom", bundle: .module)
    case .bop:
      String(localized: "function_bop", bundle: .module)
    case .cci:
      String(localized: "function_cci", bundle: .module)
    case .cmo:
      String(localized: "function_cmo", bundle: .module)
    case .roc:
      String(localized: "function_roc", bundle: .module)
    case .rocr:
      String(localized: "function_rocr", bundle: .module)
    case .aroon:
      String(localized: "function_aroon", bundle: .module)
    case .aroonosc:
      String(localized: "function_aroonosc", bundle: .module)
    case .mfi:
      String(localized: "function_mfi", bundle: .module)
    case .trix:
      String(localized: "function_trix", bundle: .module)
    case .ultosc:
      String(localized: "function_ultosc", bundle: .module)
    case .dx:
      String(localized: "function_dx", bundle: .module)
    case .minusDI:
      String(localized: "function_minus_di", bundle: .module)
    case .plusDI:
      String(localized: "function_plus_di", bundle: .module)
    case .minusDM:
      String(localized: "function_minus_dm", bundle: .module)
    case .plusDM:
      String(localized: "function_plus_dm", bundle: .module)
    case .bbands:
      String(localized: "function_bbands", bundle: .module)
    case .midpoint:
      String(localized: "function_midpoint", bundle: .module)
    case .midprice:
      String(localized: "function_midprice", bundle: .module)
    case .sar:
      String(localized: "function_sar", bundle: .module)
    case .trange:
      String(localized: "function_trange", bundle: .module)
    case .atr:
      String(localized: "function_atr", bundle: .module)
    case .natr:
      String(localized: "function_natr", bundle: .module)
    case .ad:
      String(localized: "function_ad", bundle: .module)
    case .adosc:
      String(localized: "function_adosc", bundle: .module)
    case .obv:
      String(localized: "function_obv", bundle: .module)
    case .htTrendline:
      String(localized: "function_ht_trendline", bundle: .module)
    case .htSine:
      String(localized: "function_ht_sine", bundle: .module)
    case .htTrendmode:
      String(localized: "function_ht_trendmode", bundle: .module)
    case .htDCPeriod:
      String(localized: "function_ht_dcperiod", bundle: .module)
    case .htDCPhase:
      String(localized: "function_ht_dcphase", bundle: .module)
    case .htPhasor:
      String(localized: "function_ht_phasor", bundle: .module)
    case .politicianMetadata:
      String(localized: "function_politician_metadata", bundle: .module)
    case .currencyExchangeRate:
      String(localized: "function_currency_exchange_rate", bundle: .module)
    case .fxIntraday:
      String(localized: "function_fx_intraday", bundle: .module)
    case .fxDaily:
      String(localized: "function_fx_daily", bundle: .module)
    case .fxWeekly:
      String(localized: "function_fx_weekly", bundle: .module)
    case .fxMonthly:
      String(localized: "function_fx_monthly", bundle: .module)
    case .cryptoIntraday:
      String(localized: "function_crypto_intraday", bundle: .module)
    case .digitalCurrencyDaily:
      String(localized: "function_digital_currency_daily", bundle: .module)
    case .digitalCurrencyWeekly:
      String(localized: "function_digital_currency_weekly", bundle: .module)
    case .digitalCurrencyMonthly:
      String(localized: "function_digital_currency_monthly", bundle: .module)
    case .search:
      String(localized: "function_search", bundle: .module)
    case .marketStatus:
      String(localized: "function_market_status", bundle: .module)
    case .newsSentiment:
      String(localized: "function_news_sentiment", bundle: .module)
    case .topGainersLosers:
      String(localized: "function_top_gainers_losers", bundle: .module)
    }
  }
}

extension Function: CustomDebugStringConvertible {
  public var debugDescription: String {
    rawValue
  }
}
