//
//  CashFlow.swift
//

import Foundation

/// A company's cash flow statement for one fiscal year or quarter, from `CASH_FLOW`.
///
/// Amounts are in ``reportedCurrency``. A value is `nil` when Alpha Vantage has none, which it sends as `None`.
public struct CashFlow: Codable, Hashable, Sendable {
  /// Last day of the fiscal period.
  public let fiscalDateEnding: MarketDay
  /// Currency code of the amounts, for example `USD`.
  public let reportedCurrency: String?
  /// Cash flow from operating activities.
  public let operatingCashFlow: Decimal?
  /// Payments for operating activities.
  public let paymentsForOperatingActivities: Decimal?
  /// Proceeds from operating activities.
  public let proceedsFromOperatingActivities: Decimal?
  /// Change in operating liabilities.
  public let changeInOperatingLiabilities: Decimal?
  /// Change in operating assets.
  public let changeInOperatingAssets: Decimal?
  /// Depreciation, depletion and amortization.
  public let depreciationDepletionAndAmortization: Decimal?
  /// Capital expenditures.
  public let capitalExpenditures: Decimal?
  /// Change in receivables.
  public let changeInReceivables: Decimal?
  /// Change in inventory.
  public let changeInInventory: Decimal?
  /// Profit or loss.
  public let profitLoss: Decimal?
  /// Cash flow from investing activities.
  public let cashFlowFromInvestment: Decimal?
  /// Cash flow from financing activities.
  public let cashFlowFromFinancing: Decimal?
  /// Net proceeds from, or repayments of, short-term debt.
  public let proceedsFromRepaymentsOfShortTermDebt: Decimal?
  /// Payments for repurchase of common stock.
  public let paymentsForRepurchaseOfCommonStock: Decimal?
  /// Payments for repurchase of equity.
  public let paymentsForRepurchaseOfEquity: Decimal?
  /// Payments for repurchase of preferred stock.
  public let paymentsForRepurchaseOfPreferredStock: Decimal?
  /// Dividends paid.
  public let dividendPayout: Decimal?
  /// Dividends paid on common stock.
  public let dividendPayoutCommonStock: Decimal?
  /// Dividends paid on preferred stock.
  public let dividendPayoutPreferredStock: Decimal?
  /// Proceeds from issuing common stock.
  public let proceedsFromIssuanceOfCommonStock: Decimal?
  /// Net proceeds from issuing long-term debt and capital securities.
  public let proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet: Decimal?
  /// Proceeds from issuing preferred stock.
  public let proceedsFromIssuanceOfPreferredStock: Decimal?
  /// Proceeds from repurchasing equity; negative when the company buys back shares.
  public let proceedsFromRepurchaseOfEquity: Decimal?
  /// Proceeds from sale of treasury stock.
  public let proceedsFromSaleOfTreasuryStock: Decimal?
  /// Stock-based compensation.
  public let stockBasedCompensation: Decimal?
  /// Change in cash and cash equivalents.
  public let changeInCashAndCashEquivalents: Decimal?
  /// Effect of exchange rate changes on cash.
  public let changeInExchangeRate: Decimal?
  /// Net income.
  public let netIncome: Decimal?

  /// Decodes a report; numbers arrive as strings.
  ///
  /// - Throws: `DecodingError` if the fiscal date is missing or a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.fiscalDateEnding = try container.decode(MarketDay.self, forKey: .fiscalDateEnding)
    self.reportedCurrency = try container.decodeAvailable(forKey: .reportedCurrency) { $0 }
    self.operatingCashFlow = try container.decodeAvailable(forKey: .operatingCashFlow, NumberString.decimal)
    self.paymentsForOperatingActivities = try container.decodeAvailable(forKey: .paymentsForOperatingActivities, NumberString.decimal)
    self.proceedsFromOperatingActivities = try container.decodeAvailable(forKey: .proceedsFromOperatingActivities, NumberString.decimal)
    self.changeInOperatingLiabilities = try container.decodeAvailable(forKey: .changeInOperatingLiabilities, NumberString.decimal)
    self.changeInOperatingAssets = try container.decodeAvailable(forKey: .changeInOperatingAssets, NumberString.decimal)
    self.depreciationDepletionAndAmortization = try container.decodeAvailable(forKey: .depreciationDepletionAndAmortization, NumberString.decimal)
    self.capitalExpenditures = try container.decodeAvailable(forKey: .capitalExpenditures, NumberString.decimal)
    self.changeInReceivables = try container.decodeAvailable(forKey: .changeInReceivables, NumberString.decimal)
    self.changeInInventory = try container.decodeAvailable(forKey: .changeInInventory, NumberString.decimal)
    self.profitLoss = try container.decodeAvailable(forKey: .profitLoss, NumberString.decimal)
    self.cashFlowFromInvestment = try container.decodeAvailable(forKey: .cashFlowFromInvestment, NumberString.decimal)
    self.cashFlowFromFinancing = try container.decodeAvailable(forKey: .cashFlowFromFinancing, NumberString.decimal)
    self.proceedsFromRepaymentsOfShortTermDebt = try container.decodeAvailable(forKey: .proceedsFromRepaymentsOfShortTermDebt, NumberString.decimal)
    self.paymentsForRepurchaseOfCommonStock = try container.decodeAvailable(forKey: .paymentsForRepurchaseOfCommonStock, NumberString.decimal)
    self.paymentsForRepurchaseOfEquity = try container.decodeAvailable(forKey: .paymentsForRepurchaseOfEquity, NumberString.decimal)
    self.paymentsForRepurchaseOfPreferredStock = try container.decodeAvailable(forKey: .paymentsForRepurchaseOfPreferredStock, NumberString.decimal)
    self.dividendPayout = try container.decodeAvailable(forKey: .dividendPayout, NumberString.decimal)
    self.dividendPayoutCommonStock = try container.decodeAvailable(forKey: .dividendPayoutCommonStock, NumberString.decimal)
    self.dividendPayoutPreferredStock = try container.decodeAvailable(forKey: .dividendPayoutPreferredStock, NumberString.decimal)
    self.proceedsFromIssuanceOfCommonStock = try container.decodeAvailable(forKey: .proceedsFromIssuanceOfCommonStock, NumberString.decimal)
    self.proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet = try container.decodeAvailable(forKey: .proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet, NumberString.decimal)
    self.proceedsFromIssuanceOfPreferredStock = try container.decodeAvailable(forKey: .proceedsFromIssuanceOfPreferredStock, NumberString.decimal)
    self.proceedsFromRepurchaseOfEquity = try container.decodeAvailable(forKey: .proceedsFromRepurchaseOfEquity, NumberString.decimal)
    self.proceedsFromSaleOfTreasuryStock = try container.decodeAvailable(forKey: .proceedsFromSaleOfTreasuryStock, NumberString.decimal)
    self.stockBasedCompensation = try container.decodeAvailable(forKey: .stockBasedCompensation, NumberString.decimal)
    self.changeInCashAndCashEquivalents = try container.decodeAvailable(forKey: .changeInCashAndCashEquivalents, NumberString.decimal)
    self.changeInExchangeRate = try container.decodeAvailable(forKey: .changeInExchangeRate, NumberString.decimal)
    self.netIncome = try container.decodeAvailable(forKey: .netIncome, NumberString.decimal)
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `None` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(fiscalDateEnding, forKey: .fiscalDateEnding)
    try container.encodeAvailable(reportedCurrency, forKey: .reportedCurrency)
    try container.encodeAvailable(operatingCashFlow, forKey: .operatingCashFlow)
    try container.encodeAvailable(paymentsForOperatingActivities, forKey: .paymentsForOperatingActivities)
    try container.encodeAvailable(proceedsFromOperatingActivities, forKey: .proceedsFromOperatingActivities)
    try container.encodeAvailable(changeInOperatingLiabilities, forKey: .changeInOperatingLiabilities)
    try container.encodeAvailable(changeInOperatingAssets, forKey: .changeInOperatingAssets)
    try container.encodeAvailable(depreciationDepletionAndAmortization, forKey: .depreciationDepletionAndAmortization)
    try container.encodeAvailable(capitalExpenditures, forKey: .capitalExpenditures)
    try container.encodeAvailable(changeInReceivables, forKey: .changeInReceivables)
    try container.encodeAvailable(changeInInventory, forKey: .changeInInventory)
    try container.encodeAvailable(profitLoss, forKey: .profitLoss)
    try container.encodeAvailable(cashFlowFromInvestment, forKey: .cashFlowFromInvestment)
    try container.encodeAvailable(cashFlowFromFinancing, forKey: .cashFlowFromFinancing)
    try container.encodeAvailable(proceedsFromRepaymentsOfShortTermDebt, forKey: .proceedsFromRepaymentsOfShortTermDebt)
    try container.encodeAvailable(paymentsForRepurchaseOfCommonStock, forKey: .paymentsForRepurchaseOfCommonStock)
    try container.encodeAvailable(paymentsForRepurchaseOfEquity, forKey: .paymentsForRepurchaseOfEquity)
    try container.encodeAvailable(paymentsForRepurchaseOfPreferredStock, forKey: .paymentsForRepurchaseOfPreferredStock)
    try container.encodeAvailable(dividendPayout, forKey: .dividendPayout)
    try container.encodeAvailable(dividendPayoutCommonStock, forKey: .dividendPayoutCommonStock)
    try container.encodeAvailable(dividendPayoutPreferredStock, forKey: .dividendPayoutPreferredStock)
    try container.encodeAvailable(proceedsFromIssuanceOfCommonStock, forKey: .proceedsFromIssuanceOfCommonStock)
    try container.encodeAvailable(proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet, forKey: .proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet)
    try container.encodeAvailable(proceedsFromIssuanceOfPreferredStock, forKey: .proceedsFromIssuanceOfPreferredStock)
    try container.encodeAvailable(proceedsFromRepurchaseOfEquity, forKey: .proceedsFromRepurchaseOfEquity)
    try container.encodeAvailable(proceedsFromSaleOfTreasuryStock, forKey: .proceedsFromSaleOfTreasuryStock)
    try container.encodeAvailable(stockBasedCompensation, forKey: .stockBasedCompensation)
    try container.encodeAvailable(changeInCashAndCashEquivalents, forKey: .changeInCashAndCashEquivalents)
    try container.encodeAvailable(changeInExchangeRate, forKey: .changeInExchangeRate)
    try container.encodeAvailable(netIncome, forKey: .netIncome)
  }

  private enum CodingKeys: String, CodingKey {
    case fiscalDateEnding
    case reportedCurrency
    case operatingCashFlow = "operatingCashflow"
    case paymentsForOperatingActivities
    case proceedsFromOperatingActivities
    case changeInOperatingLiabilities
    case changeInOperatingAssets
    case depreciationDepletionAndAmortization
    case capitalExpenditures
    case changeInReceivables
    case changeInInventory
    case profitLoss
    case cashFlowFromInvestment = "cashflowFromInvestment"
    case cashFlowFromFinancing = "cashflowFromFinancing"
    case proceedsFromRepaymentsOfShortTermDebt
    case paymentsForRepurchaseOfCommonStock
    case paymentsForRepurchaseOfEquity
    case paymentsForRepurchaseOfPreferredStock
    case dividendPayout
    case dividendPayoutCommonStock
    case dividendPayoutPreferredStock
    case proceedsFromIssuanceOfCommonStock
    case proceedsFromIssuanceOfLongTermDebtAndCapitalSecuritiesNet
    case proceedsFromIssuanceOfPreferredStock
    case proceedsFromRepurchaseOfEquity
    case proceedsFromSaleOfTreasuryStock
    case stockBasedCompensation
    case changeInCashAndCashEquivalents
    case changeInExchangeRate
    case netIncome
  }
}
