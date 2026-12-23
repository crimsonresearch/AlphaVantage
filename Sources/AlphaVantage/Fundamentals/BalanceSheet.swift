//
//  BalanceSheet.swift
//

import Foundation

/// A company's balance sheet for one fiscal year or quarter, from `BALANCE_SHEET`.
///
/// Amounts are in ``reportedCurrency``. A value is `nil` when Alpha Vantage has none, which it sends as `None`.
public struct BalanceSheet: Codable, Hashable, Sendable {
  /// Last day of the fiscal period.
  public let fiscalDateEnding: MarketDay
  /// Currency code of the amounts, for example `USD`.
  public let reportedCurrency: String?
  /// Total assets.
  public let totalAssets: Decimal?
  /// Total current assets.
  public let totalCurrentAssets: Decimal?
  /// Cash and cash equivalents, at carrying value.
  public let cashAndCashEquivalentsAtCarryingValue: Decimal?
  /// Cash and short-term investments.
  public let cashAndShortTermInvestments: Decimal?
  /// Inventory.
  public let inventory: Decimal?
  /// Net receivables due within a year.
  public let currentNetReceivables: Decimal?
  /// Total non-current assets.
  public let totalNonCurrentAssets: Decimal?
  /// Property, plant and equipment.
  public let propertyPlantEquipment: Decimal?
  /// Accumulated depreciation and amortization of property, plant and equipment.
  public let accumulatedDepreciationAmortizationPPE: Decimal?
  /// Intangible assets.
  public let intangibleAssets: Decimal?
  /// Intangible assets, excluding goodwill.
  public let intangibleAssetsExcludingGoodwill: Decimal?
  /// Goodwill.
  public let goodwill: Decimal?
  /// Investments.
  public let investments: Decimal?
  /// Long-term investments.
  public let longTermInvestments: Decimal?
  /// Short-term investments.
  public let shortTermInvestments: Decimal?
  /// Other current assets.
  public let otherCurrentAssets: Decimal?
  /// Other non-current assets.
  public let otherNonCurrentAssets: Decimal?
  /// Total liabilities.
  public let totalLiabilities: Decimal?
  /// Total current liabilities.
  public let totalCurrentLiabilities: Decimal?
  /// Current accounts payable.
  public let currentAccountsPayable: Decimal?
  /// Deferred revenue.
  public let deferredRevenue: Decimal?
  /// Current debt.
  public let currentDebt: Decimal?
  /// Short-term debt.
  public let shortTermDebt: Decimal?
  /// Total non-current liabilities.
  public let totalNonCurrentLiabilities: Decimal?
  /// Capital lease obligations.
  public let capitalLeaseObligations: Decimal?
  /// Long-term debt.
  public let longTermDebt: Decimal?
  /// Long-term debt due within a year.
  public let currentLongTermDebt: Decimal?
  /// Long-term debt due after a year.
  public let longTermDebtNoncurrent: Decimal?
  /// Total short-term and long-term debt.
  public let shortLongTermDebtTotal: Decimal?
  /// Other current liabilities.
  public let otherCurrentLiabilities: Decimal?
  /// Other non-current liabilities.
  public let otherNonCurrentLiabilities: Decimal?
  /// Total shareholder equity.
  public let totalShareholderEquity: Decimal?
  /// Treasury stock.
  public let treasuryStock: Decimal?
  /// Retained earnings.
  public let retainedEarnings: Decimal?
  /// Common stock.
  public let commonStock: Decimal?
  /// Number of common shares outstanding.
  public let commonStockSharesOutstanding: Int64?

  /// Decodes a report; numbers arrive as strings.
  ///
  /// - Throws: `DecodingError` if the fiscal date is missing or a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.fiscalDateEnding = try container.decode(MarketDay.self, forKey: .fiscalDateEnding)
    self.reportedCurrency = try container.decodeAvailable(forKey: .reportedCurrency) { $0 }
    self.totalAssets = try container.decodeAvailable(forKey: .totalAssets, NumberString.decimal)
    self.totalCurrentAssets = try container.decodeAvailable(forKey: .totalCurrentAssets, NumberString.decimal)
    self.cashAndCashEquivalentsAtCarryingValue = try container.decodeAvailable(forKey: .cashAndCashEquivalentsAtCarryingValue, NumberString.decimal)
    self.cashAndShortTermInvestments = try container.decodeAvailable(forKey: .cashAndShortTermInvestments, NumberString.decimal)
    self.inventory = try container.decodeAvailable(forKey: .inventory, NumberString.decimal)
    self.currentNetReceivables = try container.decodeAvailable(forKey: .currentNetReceivables, NumberString.decimal)
    self.totalNonCurrentAssets = try container.decodeAvailable(forKey: .totalNonCurrentAssets, NumberString.decimal)
    self.propertyPlantEquipment = try container.decodeAvailable(forKey: .propertyPlantEquipment, NumberString.decimal)
    self.accumulatedDepreciationAmortizationPPE = try container.decodeAvailable(forKey: .accumulatedDepreciationAmortizationPPE, NumberString.decimal)
    self.intangibleAssets = try container.decodeAvailable(forKey: .intangibleAssets, NumberString.decimal)
    self.intangibleAssetsExcludingGoodwill = try container.decodeAvailable(forKey: .intangibleAssetsExcludingGoodwill, NumberString.decimal)
    self.goodwill = try container.decodeAvailable(forKey: .goodwill, NumberString.decimal)
    self.investments = try container.decodeAvailable(forKey: .investments, NumberString.decimal)
    self.longTermInvestments = try container.decodeAvailable(forKey: .longTermInvestments, NumberString.decimal)
    self.shortTermInvestments = try container.decodeAvailable(forKey: .shortTermInvestments, NumberString.decimal)
    self.otherCurrentAssets = try container.decodeAvailable(forKey: .otherCurrentAssets, NumberString.decimal)
    self.otherNonCurrentAssets = try container.decodeAvailable(forKey: .otherNonCurrentAssets, NumberString.decimal)
    self.totalLiabilities = try container.decodeAvailable(forKey: .totalLiabilities, NumberString.decimal)
    self.totalCurrentLiabilities = try container.decodeAvailable(forKey: .totalCurrentLiabilities, NumberString.decimal)
    self.currentAccountsPayable = try container.decodeAvailable(forKey: .currentAccountsPayable, NumberString.decimal)
    self.deferredRevenue = try container.decodeAvailable(forKey: .deferredRevenue, NumberString.decimal)
    self.currentDebt = try container.decodeAvailable(forKey: .currentDebt, NumberString.decimal)
    self.shortTermDebt = try container.decodeAvailable(forKey: .shortTermDebt, NumberString.decimal)
    self.totalNonCurrentLiabilities = try container.decodeAvailable(forKey: .totalNonCurrentLiabilities, NumberString.decimal)
    self.capitalLeaseObligations = try container.decodeAvailable(forKey: .capitalLeaseObligations, NumberString.decimal)
    self.longTermDebt = try container.decodeAvailable(forKey: .longTermDebt, NumberString.decimal)
    self.currentLongTermDebt = try container.decodeAvailable(forKey: .currentLongTermDebt, NumberString.decimal)
    self.longTermDebtNoncurrent = try container.decodeAvailable(forKey: .longTermDebtNoncurrent, NumberString.decimal)
    self.shortLongTermDebtTotal = try container.decodeAvailable(forKey: .shortLongTermDebtTotal, NumberString.decimal)
    self.otherCurrentLiabilities = try container.decodeAvailable(forKey: .otherCurrentLiabilities, NumberString.decimal)
    self.otherNonCurrentLiabilities = try container.decodeAvailable(forKey: .otherNonCurrentLiabilities, NumberString.decimal)
    self.totalShareholderEquity = try container.decodeAvailable(forKey: .totalShareholderEquity, NumberString.decimal)
    self.treasuryStock = try container.decodeAvailable(forKey: .treasuryStock, NumberString.decimal)
    self.retainedEarnings = try container.decodeAvailable(forKey: .retainedEarnings, NumberString.decimal)
    self.commonStock = try container.decodeAvailable(forKey: .commonStock, NumberString.decimal)
    self.commonStockSharesOutstanding = try container.decodeAvailable(forKey: .commonStockSharesOutstanding) { Int64($0) }
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `None` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(fiscalDateEnding, forKey: .fiscalDateEnding)
    try container.encodeAvailable(reportedCurrency, forKey: .reportedCurrency)
    try container.encodeAvailable(totalAssets, forKey: .totalAssets)
    try container.encodeAvailable(totalCurrentAssets, forKey: .totalCurrentAssets)
    try container.encodeAvailable(cashAndCashEquivalentsAtCarryingValue, forKey: .cashAndCashEquivalentsAtCarryingValue)
    try container.encodeAvailable(cashAndShortTermInvestments, forKey: .cashAndShortTermInvestments)
    try container.encodeAvailable(inventory, forKey: .inventory)
    try container.encodeAvailable(currentNetReceivables, forKey: .currentNetReceivables)
    try container.encodeAvailable(totalNonCurrentAssets, forKey: .totalNonCurrentAssets)
    try container.encodeAvailable(propertyPlantEquipment, forKey: .propertyPlantEquipment)
    try container.encodeAvailable(accumulatedDepreciationAmortizationPPE, forKey: .accumulatedDepreciationAmortizationPPE)
    try container.encodeAvailable(intangibleAssets, forKey: .intangibleAssets)
    try container.encodeAvailable(intangibleAssetsExcludingGoodwill, forKey: .intangibleAssetsExcludingGoodwill)
    try container.encodeAvailable(goodwill, forKey: .goodwill)
    try container.encodeAvailable(investments, forKey: .investments)
    try container.encodeAvailable(longTermInvestments, forKey: .longTermInvestments)
    try container.encodeAvailable(shortTermInvestments, forKey: .shortTermInvestments)
    try container.encodeAvailable(otherCurrentAssets, forKey: .otherCurrentAssets)
    try container.encodeAvailable(otherNonCurrentAssets, forKey: .otherNonCurrentAssets)
    try container.encodeAvailable(totalLiabilities, forKey: .totalLiabilities)
    try container.encodeAvailable(totalCurrentLiabilities, forKey: .totalCurrentLiabilities)
    try container.encodeAvailable(currentAccountsPayable, forKey: .currentAccountsPayable)
    try container.encodeAvailable(deferredRevenue, forKey: .deferredRevenue)
    try container.encodeAvailable(currentDebt, forKey: .currentDebt)
    try container.encodeAvailable(shortTermDebt, forKey: .shortTermDebt)
    try container.encodeAvailable(totalNonCurrentLiabilities, forKey: .totalNonCurrentLiabilities)
    try container.encodeAvailable(capitalLeaseObligations, forKey: .capitalLeaseObligations)
    try container.encodeAvailable(longTermDebt, forKey: .longTermDebt)
    try container.encodeAvailable(currentLongTermDebt, forKey: .currentLongTermDebt)
    try container.encodeAvailable(longTermDebtNoncurrent, forKey: .longTermDebtNoncurrent)
    try container.encodeAvailable(shortLongTermDebtTotal, forKey: .shortLongTermDebtTotal)
    try container.encodeAvailable(otherCurrentLiabilities, forKey: .otherCurrentLiabilities)
    try container.encodeAvailable(otherNonCurrentLiabilities, forKey: .otherNonCurrentLiabilities)
    try container.encodeAvailable(totalShareholderEquity, forKey: .totalShareholderEquity)
    try container.encodeAvailable(treasuryStock, forKey: .treasuryStock)
    try container.encodeAvailable(retainedEarnings, forKey: .retainedEarnings)
    try container.encodeAvailable(commonStock, forKey: .commonStock)
    try container.encodeAvailable(commonStockSharesOutstanding, forKey: .commonStockSharesOutstanding)
  }

  private enum CodingKeys: String, CodingKey {
    case fiscalDateEnding
    case reportedCurrency
    case totalAssets
    case totalCurrentAssets
    case cashAndCashEquivalentsAtCarryingValue
    case cashAndShortTermInvestments
    case inventory
    case currentNetReceivables
    case totalNonCurrentAssets
    case propertyPlantEquipment
    case accumulatedDepreciationAmortizationPPE
    case intangibleAssets
    case intangibleAssetsExcludingGoodwill
    case goodwill
    case investments
    case longTermInvestments
    case shortTermInvestments
    case otherCurrentAssets
    case otherNonCurrentAssets
    case totalLiabilities
    case totalCurrentLiabilities
    case currentAccountsPayable
    case deferredRevenue
    case currentDebt
    case shortTermDebt
    case totalNonCurrentLiabilities
    case capitalLeaseObligations
    case longTermDebt
    case currentLongTermDebt
    case longTermDebtNoncurrent
    case shortLongTermDebtTotal
    case otherCurrentLiabilities
    case otherNonCurrentLiabilities
    case totalShareholderEquity
    case treasuryStock
    case retainedEarnings
    case commonStock
    case commonStockSharesOutstanding
  }
}
