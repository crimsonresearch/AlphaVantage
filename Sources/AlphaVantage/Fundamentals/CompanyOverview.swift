//
//  CompanyOverview.swift
//

import Foundation

/// Company information, financial ratios and key metrics for an equity, from `OVERVIEW`.
///
/// A metric is `nil` when Alpha Vantage has no value for it: the field is missing, `null`, empty, `None` or `-`.
/// Currency amounts are `Decimal`; ratios and percentages are `Double`.
public struct CompanyOverview: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// Kind of security, for example `Common Stock`.
  public let assetType: String
  /// Company name.
  public let name: String
  /// Description of the company's business.
  public let description: String?
  /// SEC Central Index Key, without leading zeros.
  public let cik: String?
  /// Listing exchange, for example `NYSE`.
  public let exchange: String?
  /// Currency code, for example `USD`.
  public let currency: String?
  /// Country, for example `USA`.
  public let country: String?
  /// Sector, in capitals as sent.
  public let sector: String?
  /// Industry, in capitals as sent.
  public let industry: String?
  /// Headquarters address.
  public let address: String?
  /// Company website, as sent.
  public let officialSite: String?
  /// Month the fiscal year ends, for example `December`.
  public let fiscalYearEnd: String?
  /// Last day of the latest reported quarter.
  public let latestQuarter: MarketDay?
  /// Market capitalization.
  public let marketCapitalization: Decimal?
  /// Earnings before interest, taxes, depreciation and amortization.
  public let ebitda: Decimal?
  /// Price-to-earnings ratio.
  public let peRatio: Double?
  /// Price/earnings-to-growth ratio.
  public let pegRatio: Double?
  /// Book value per share.
  public let bookValue: Decimal?
  /// Annual dividend per share.
  public let dividendPerShare: Decimal?
  /// Dividend yield as a fraction (`0.0252` is 2.52%).
  public let dividendYield: Double?
  /// Earnings per share.
  public let eps: Decimal?
  /// Revenue per share, trailing twelve months.
  public let revenuePerShareTTM: Decimal?
  /// Profit margin as a fraction.
  public let profitMargin: Double?
  /// Operating margin as a fraction, trailing twelve months.
  public let operatingMarginTTM: Double?
  /// Return on assets as a fraction, trailing twelve months.
  public let returnOnAssetsTTM: Double?
  /// Return on equity as a fraction, trailing twelve months.
  public let returnOnEquityTTM: Double?
  /// Revenue, trailing twelve months.
  public let revenueTTM: Decimal?
  /// Gross profit, trailing twelve months.
  public let grossProfitTTM: Decimal?
  /// Diluted earnings per share, trailing twelve months.
  public let dilutedEPSTTM: Decimal?
  /// Quarterly earnings growth, year over year, as a fraction.
  public let quarterlyEarningsGrowthYOY: Double?
  /// Quarterly revenue growth, year over year, as a fraction.
  public let quarterlyRevenueGrowthYOY: Double?
  /// Analysts' target price.
  public let analystTargetPrice: Decimal?
  /// Number of strong buy ratings.
  public let analystRatingStrongBuy: Int64?
  /// Number of buy ratings.
  public let analystRatingBuy: Int64?
  /// Number of hold ratings.
  public let analystRatingHold: Int64?
  /// Number of sell ratings.
  public let analystRatingSell: Int64?
  /// Number of strong sell ratings.
  public let analystRatingStrongSell: Int64?
  /// Trailing price-to-earnings ratio.
  public let trailingPE: Double?
  /// Forward price-to-earnings ratio.
  public let forwardPE: Double?
  /// Price-to-sales ratio, trailing twelve months.
  public let priceToSalesRatioTTM: Double?
  /// Price-to-book ratio.
  public let priceToBookRatio: Double?
  /// Enterprise value to revenue.
  public let evToRevenue: Double?
  /// Enterprise value to EBITDA.
  public let evToEBITDA: Double?
  /// Beta: volatility relative to the market.
  public let beta: Double?
  /// Highest price in the last 52 weeks.
  public let week52High: Decimal?
  /// Lowest price in the last 52 weeks.
  public let week52Low: Decimal?
  /// 50-day moving average price.
  public let day50MovingAverage: Decimal?
  /// 200-day moving average price.
  public let day200MovingAverage: Decimal?
  /// Shares outstanding.
  public let sharesOutstanding: Int64?
  /// Shares available for public trading.
  public let sharesFloat: Int64?
  /// Shares held by insiders, in percentage points (`0.162` is 0.162%).
  public let percentInsiders: Double?
  /// Shares held by institutions, in percentage points (`64.63` is 64.63%).
  public let percentInstitutions: Double?
  /// Dividend payment date.
  public let dividendDate: MarketDay?
  /// Ex-dividend date.
  public let exDividendDate: MarketDay?

  /// Decodes a response; numbers arrive as strings.
  ///
  /// - Throws: `DecodingError` if the symbol, asset type or name is missing, as in the empty object sent for an
  ///   unknown symbol, or if a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    func value<T>(_ key: CodingKeys, _ parse: (String) -> T?) throws -> T? {
      guard let string = try container.decodeIfPresent(String.self, forKey: key), !["", "None", "-"].contains(string) else {
        return nil
      }
      guard let value = parse(string) else {
        throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Not a valid \(T.self): \(string)")
      }
      return value
    }
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.assetType = try container.decode(String.self, forKey: .assetType)
    self.name = try container.decode(String.self, forKey: .name)
    self.description = try value(.description) { $0 }
    self.cik = try value(.cik) { $0 }
    self.exchange = try value(.exchange) { $0 }
    self.currency = try value(.currency) { $0 }
    self.country = try value(.country) { $0 }
    self.sector = try value(.sector) { $0 }
    self.industry = try value(.industry) { $0 }
    self.address = try value(.address) { $0 }
    self.officialSite = try value(.officialSite) { $0 }
    self.fiscalYearEnd = try value(.fiscalYearEnd) { $0 }
    self.latestQuarter = try value(.latestQuarter) { MarketDay($0) }
    self.marketCapitalization = try value(.marketCapitalization, NumberString.decimal)
    self.ebitda = try value(.ebitda, NumberString.decimal)
    self.peRatio = try value(.peRatio) { NumberString.decimal($0)?.doubleValue }
    self.pegRatio = try value(.pegRatio) { NumberString.decimal($0)?.doubleValue }
    self.bookValue = try value(.bookValue, NumberString.decimal)
    self.dividendPerShare = try value(.dividendPerShare, NumberString.decimal)
    self.dividendYield = try value(.dividendYield) { NumberString.decimal($0)?.doubleValue }
    self.eps = try value(.eps, NumberString.decimal)
    self.revenuePerShareTTM = try value(.revenuePerShareTTM, NumberString.decimal)
    self.profitMargin = try value(.profitMargin) { NumberString.decimal($0)?.doubleValue }
    self.operatingMarginTTM = try value(.operatingMarginTTM) { NumberString.decimal($0)?.doubleValue }
    self.returnOnAssetsTTM = try value(.returnOnAssetsTTM) { NumberString.decimal($0)?.doubleValue }
    self.returnOnEquityTTM = try value(.returnOnEquityTTM) { NumberString.decimal($0)?.doubleValue }
    self.revenueTTM = try value(.revenueTTM, NumberString.decimal)
    self.grossProfitTTM = try value(.grossProfitTTM, NumberString.decimal)
    self.dilutedEPSTTM = try value(.dilutedEPSTTM, NumberString.decimal)
    self.quarterlyEarningsGrowthYOY = try value(.quarterlyEarningsGrowthYOY) { NumberString.decimal($0)?.doubleValue }
    self.quarterlyRevenueGrowthYOY = try value(.quarterlyRevenueGrowthYOY) { NumberString.decimal($0)?.doubleValue }
    self.analystTargetPrice = try value(.analystTargetPrice, NumberString.decimal)
    self.analystRatingStrongBuy = try value(.analystRatingStrongBuy) { Int64($0) }
    self.analystRatingBuy = try value(.analystRatingBuy) { Int64($0) }
    self.analystRatingHold = try value(.analystRatingHold) { Int64($0) }
    self.analystRatingSell = try value(.analystRatingSell) { Int64($0) }
    self.analystRatingStrongSell = try value(.analystRatingStrongSell) { Int64($0) }
    self.trailingPE = try value(.trailingPE) { NumberString.decimal($0)?.doubleValue }
    self.forwardPE = try value(.forwardPE) { NumberString.decimal($0)?.doubleValue }
    self.priceToSalesRatioTTM = try value(.priceToSalesRatioTTM) { NumberString.decimal($0)?.doubleValue }
    self.priceToBookRatio = try value(.priceToBookRatio) { NumberString.decimal($0)?.doubleValue }
    self.evToRevenue = try value(.evToRevenue) { NumberString.decimal($0)?.doubleValue }
    self.evToEBITDA = try value(.evToEBITDA) { NumberString.decimal($0)?.doubleValue }
    self.beta = try value(.beta) { NumberString.decimal($0)?.doubleValue }
    self.week52High = try value(.week52High, NumberString.decimal)
    self.week52Low = try value(.week52Low, NumberString.decimal)
    self.day50MovingAverage = try value(.day50MovingAverage, NumberString.decimal)
    self.day200MovingAverage = try value(.day200MovingAverage, NumberString.decimal)
    self.sharesOutstanding = try value(.sharesOutstanding) { Int64($0) }
    self.sharesFloat = try value(.sharesFloat) { Int64($0) }
    self.percentInsiders = try value(.percentInsiders) { NumberString.decimal($0)?.doubleValue }
    self.percentInstitutions = try value(.percentInstitutions) { NumberString.decimal($0)?.doubleValue }
    self.dividendDate = try value(.dividendDate) { MarketDay($0) }
    self.exDividendDate = try value(.exDividendDate) { MarketDay($0) }
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `None` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    func encode(_ value: (some CustomStringConvertible)?, _ key: CodingKeys) throws {
      try container.encode(value?.description ?? "None", forKey: key)
    }
    // Through Decimal, because Double's description uses an exponent for small values and decoding rejects those.
    func encode(_ value: Double?, _ key: CodingKeys) throws {
      try encode(value.map { Decimal(string: "\($0)")?.description ?? "\($0)" }, key)
    }
    try container.encode(symbol, forKey: .symbol)
    try container.encode(assetType, forKey: .assetType)
    try container.encode(name, forKey: .name)
    try encode(description, .description)
    try encode(cik, .cik)
    try encode(exchange, .exchange)
    try encode(currency, .currency)
    try encode(country, .country)
    try encode(sector, .sector)
    try encode(industry, .industry)
    try encode(address, .address)
    try encode(officialSite, .officialSite)
    try encode(fiscalYearEnd, .fiscalYearEnd)
    try encode(latestQuarter?.rawValue, .latestQuarter)
    try encode(marketCapitalization, .marketCapitalization)
    try encode(ebitda, .ebitda)
    try encode(peRatio, .peRatio)
    try encode(pegRatio, .pegRatio)
    try encode(bookValue, .bookValue)
    try encode(dividendPerShare, .dividendPerShare)
    try encode(dividendYield, .dividendYield)
    try encode(eps, .eps)
    try encode(revenuePerShareTTM, .revenuePerShareTTM)
    try encode(profitMargin, .profitMargin)
    try encode(operatingMarginTTM, .operatingMarginTTM)
    try encode(returnOnAssetsTTM, .returnOnAssetsTTM)
    try encode(returnOnEquityTTM, .returnOnEquityTTM)
    try encode(revenueTTM, .revenueTTM)
    try encode(grossProfitTTM, .grossProfitTTM)
    try encode(dilutedEPSTTM, .dilutedEPSTTM)
    try encode(quarterlyEarningsGrowthYOY, .quarterlyEarningsGrowthYOY)
    try encode(quarterlyRevenueGrowthYOY, .quarterlyRevenueGrowthYOY)
    try encode(analystTargetPrice, .analystTargetPrice)
    try encode(analystRatingStrongBuy, .analystRatingStrongBuy)
    try encode(analystRatingBuy, .analystRatingBuy)
    try encode(analystRatingHold, .analystRatingHold)
    try encode(analystRatingSell, .analystRatingSell)
    try encode(analystRatingStrongSell, .analystRatingStrongSell)
    try encode(trailingPE, .trailingPE)
    try encode(forwardPE, .forwardPE)
    try encode(priceToSalesRatioTTM, .priceToSalesRatioTTM)
    try encode(priceToBookRatio, .priceToBookRatio)
    try encode(evToRevenue, .evToRevenue)
    try encode(evToEBITDA, .evToEBITDA)
    try encode(beta, .beta)
    try encode(week52High, .week52High)
    try encode(week52Low, .week52Low)
    try encode(day50MovingAverage, .day50MovingAverage)
    try encode(day200MovingAverage, .day200MovingAverage)
    try encode(sharesOutstanding, .sharesOutstanding)
    try encode(sharesFloat, .sharesFloat)
    try encode(percentInsiders, .percentInsiders)
    try encode(percentInstitutions, .percentInstitutions)
    try encode(dividendDate?.rawValue, .dividendDate)
    try encode(exDividendDate?.rawValue, .exDividendDate)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol = "Symbol"
    case assetType = "AssetType"
    case name = "Name"
    case description = "Description"
    case cik = "CIK"
    case exchange = "Exchange"
    case currency = "Currency"
    case country = "Country"
    case sector = "Sector"
    case industry = "Industry"
    case address = "Address"
    case officialSite = "OfficialSite"
    case fiscalYearEnd = "FiscalYearEnd"
    case latestQuarter = "LatestQuarter"
    case marketCapitalization = "MarketCapitalization"
    case ebitda = "EBITDA"
    case peRatio = "PERatio"
    case pegRatio = "PEGRatio"
    case bookValue = "BookValue"
    case dividendPerShare = "DividendPerShare"
    case dividendYield = "DividendYield"
    case eps = "EPS"
    case revenuePerShareTTM = "RevenuePerShareTTM"
    case profitMargin = "ProfitMargin"
    case operatingMarginTTM = "OperatingMarginTTM"
    case returnOnAssetsTTM = "ReturnOnAssetsTTM"
    case returnOnEquityTTM = "ReturnOnEquityTTM"
    case revenueTTM = "RevenueTTM"
    case grossProfitTTM = "GrossProfitTTM"
    case dilutedEPSTTM = "DilutedEPSTTM"
    case quarterlyEarningsGrowthYOY = "QuarterlyEarningsGrowthYOY"
    case quarterlyRevenueGrowthYOY = "QuarterlyRevenueGrowthYOY"
    case analystTargetPrice = "AnalystTargetPrice"
    case analystRatingStrongBuy = "AnalystRatingStrongBuy"
    case analystRatingBuy = "AnalystRatingBuy"
    case analystRatingHold = "AnalystRatingHold"
    case analystRatingSell = "AnalystRatingSell"
    case analystRatingStrongSell = "AnalystRatingStrongSell"
    case trailingPE = "TrailingPE"
    case forwardPE = "ForwardPE"
    case priceToSalesRatioTTM = "PriceToSalesRatioTTM"
    case priceToBookRatio = "PriceToBookRatio"
    case evToRevenue = "EVToRevenue"
    case evToEBITDA = "EVToEBITDA"
    case beta = "Beta"
    case week52High = "52WeekHigh"
    case week52Low = "52WeekLow"
    case day50MovingAverage = "50DayMovingAverage"
    case day200MovingAverage = "200DayMovingAverage"
    case sharesOutstanding = "SharesOutstanding"
    case sharesFloat = "SharesFloat"
    case percentInsiders = "PercentInsiders"
    case percentInstitutions = "PercentInstitutions"
    case dividendDate = "DividendDate"
    case exDividendDate = "ExDividendDate"
  }
}
