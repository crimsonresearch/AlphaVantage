//
//  IncomeStatement.swift
//

import Foundation

/// A company's income statement for one fiscal year or quarter, from `INCOME_STATEMENT`.
///
/// Amounts are in ``reportedCurrency``. A value is `nil` when Alpha Vantage has none, which it sends as `None`.
public struct IncomeStatement: Codable, Hashable, Sendable {
  /// Last day of the fiscal period.
  public let fiscalDateEnding: MarketDay
  /// Currency code of the amounts, for example `USD`.
  public let reportedCurrency: String?
  /// Gross profit.
  public let grossProfit: Decimal?
  /// Total revenue.
  public let totalRevenue: Decimal?
  /// Cost of revenue.
  public let costOfRevenue: Decimal?
  /// Cost of goods and services sold.
  public let costOfGoodsAndServicesSold: Decimal?
  /// Operating income.
  public let operatingIncome: Decimal?
  /// Selling, general and administrative expenses.
  public let sellingGeneralAndAdministrative: Decimal?
  /// Research and development expenses.
  public let researchAndDevelopment: Decimal?
  /// Operating expenses.
  public let operatingExpenses: Decimal?
  /// Net investment income.
  public let investmentIncomeNet: Decimal?
  /// Net interest income.
  public let netInterestIncome: Decimal?
  /// Interest income.
  public let interestIncome: Decimal?
  /// Interest expense.
  public let interestExpense: Decimal?
  /// Non-interest income.
  public let nonInterestIncome: Decimal?
  /// Other non-operating income.
  public let otherNonOperatingIncome: Decimal?
  /// Depreciation.
  public let depreciation: Decimal?
  /// Depreciation and amortization.
  public let depreciationAndAmortization: Decimal?
  /// Income before tax.
  public let incomeBeforeTax: Decimal?
  /// Income tax expense.
  public let incomeTaxExpense: Decimal?
  /// Interest and debt expense.
  public let interestAndDebtExpense: Decimal?
  /// Net income from continuing operations.
  public let netIncomeFromContinuingOperations: Decimal?
  /// Comprehensive income, net of tax.
  public let comprehensiveIncomeNetOfTax: Decimal?
  /// Earnings before interest and taxes.
  public let ebit: Decimal?
  /// Earnings before interest, taxes, depreciation and amortization.
  public let ebitda: Decimal?
  /// Net income.
  public let netIncome: Decimal?

  /// Decodes a report; numbers arrive as strings.
  ///
  /// - Throws: `DecodingError` if the fiscal date is missing or a value that is present is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.fiscalDateEnding = try container.decode(MarketDay.self, forKey: .fiscalDateEnding)
    self.reportedCurrency = try container.decodeAvailable(forKey: .reportedCurrency) { $0 }
    self.grossProfit = try container.decodeAvailable(forKey: .grossProfit, NumberString.decimal)
    self.totalRevenue = try container.decodeAvailable(forKey: .totalRevenue, NumberString.decimal)
    self.costOfRevenue = try container.decodeAvailable(forKey: .costOfRevenue, NumberString.decimal)
    self.costOfGoodsAndServicesSold = try container.decodeAvailable(forKey: .costOfGoodsAndServicesSold, NumberString.decimal)
    self.operatingIncome = try container.decodeAvailable(forKey: .operatingIncome, NumberString.decimal)
    self.sellingGeneralAndAdministrative = try container.decodeAvailable(forKey: .sellingGeneralAndAdministrative, NumberString.decimal)
    self.researchAndDevelopment = try container.decodeAvailable(forKey: .researchAndDevelopment, NumberString.decimal)
    self.operatingExpenses = try container.decodeAvailable(forKey: .operatingExpenses, NumberString.decimal)
    self.investmentIncomeNet = try container.decodeAvailable(forKey: .investmentIncomeNet, NumberString.decimal)
    self.netInterestIncome = try container.decodeAvailable(forKey: .netInterestIncome, NumberString.decimal)
    self.interestIncome = try container.decodeAvailable(forKey: .interestIncome, NumberString.decimal)
    self.interestExpense = try container.decodeAvailable(forKey: .interestExpense, NumberString.decimal)
    self.nonInterestIncome = try container.decodeAvailable(forKey: .nonInterestIncome, NumberString.decimal)
    self.otherNonOperatingIncome = try container.decodeAvailable(forKey: .otherNonOperatingIncome, NumberString.decimal)
    self.depreciation = try container.decodeAvailable(forKey: .depreciation, NumberString.decimal)
    self.depreciationAndAmortization = try container.decodeAvailable(forKey: .depreciationAndAmortization, NumberString.decimal)
    self.incomeBeforeTax = try container.decodeAvailable(forKey: .incomeBeforeTax, NumberString.decimal)
    self.incomeTaxExpense = try container.decodeAvailable(forKey: .incomeTaxExpense, NumberString.decimal)
    self.interestAndDebtExpense = try container.decodeAvailable(forKey: .interestAndDebtExpense, NumberString.decimal)
    self.netIncomeFromContinuingOperations = try container.decodeAvailable(forKey: .netIncomeFromContinuingOperations, NumberString.decimal)
    self.comprehensiveIncomeNetOfTax = try container.decodeAvailable(forKey: .comprehensiveIncomeNetOfTax, NumberString.decimal)
    self.ebit = try container.decodeAvailable(forKey: .ebit, NumberString.decimal)
    self.ebitda = try container.decodeAvailable(forKey: .ebitda, NumberString.decimal)
    self.netIncome = try container.decodeAvailable(forKey: .netIncome, NumberString.decimal)
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `None` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(fiscalDateEnding, forKey: .fiscalDateEnding)
    try container.encodeAvailable(reportedCurrency, forKey: .reportedCurrency)
    try container.encodeAvailable(grossProfit, forKey: .grossProfit)
    try container.encodeAvailable(totalRevenue, forKey: .totalRevenue)
    try container.encodeAvailable(costOfRevenue, forKey: .costOfRevenue)
    try container.encodeAvailable(costOfGoodsAndServicesSold, forKey: .costOfGoodsAndServicesSold)
    try container.encodeAvailable(operatingIncome, forKey: .operatingIncome)
    try container.encodeAvailable(sellingGeneralAndAdministrative, forKey: .sellingGeneralAndAdministrative)
    try container.encodeAvailable(researchAndDevelopment, forKey: .researchAndDevelopment)
    try container.encodeAvailable(operatingExpenses, forKey: .operatingExpenses)
    try container.encodeAvailable(investmentIncomeNet, forKey: .investmentIncomeNet)
    try container.encodeAvailable(netInterestIncome, forKey: .netInterestIncome)
    try container.encodeAvailable(interestIncome, forKey: .interestIncome)
    try container.encodeAvailable(interestExpense, forKey: .interestExpense)
    try container.encodeAvailable(nonInterestIncome, forKey: .nonInterestIncome)
    try container.encodeAvailable(otherNonOperatingIncome, forKey: .otherNonOperatingIncome)
    try container.encodeAvailable(depreciation, forKey: .depreciation)
    try container.encodeAvailable(depreciationAndAmortization, forKey: .depreciationAndAmortization)
    try container.encodeAvailable(incomeBeforeTax, forKey: .incomeBeforeTax)
    try container.encodeAvailable(incomeTaxExpense, forKey: .incomeTaxExpense)
    try container.encodeAvailable(interestAndDebtExpense, forKey: .interestAndDebtExpense)
    try container.encodeAvailable(netIncomeFromContinuingOperations, forKey: .netIncomeFromContinuingOperations)
    try container.encodeAvailable(comprehensiveIncomeNetOfTax, forKey: .comprehensiveIncomeNetOfTax)
    try container.encodeAvailable(ebit, forKey: .ebit)
    try container.encodeAvailable(ebitda, forKey: .ebitda)
    try container.encodeAvailable(netIncome, forKey: .netIncome)
  }

  private enum CodingKeys: String, CodingKey {
    case fiscalDateEnding
    case reportedCurrency
    case grossProfit
    case totalRevenue
    case costOfRevenue
    case costOfGoodsAndServicesSold = "costofGoodsAndServicesSold"
    case operatingIncome
    case sellingGeneralAndAdministrative
    case researchAndDevelopment
    case operatingExpenses
    case investmentIncomeNet
    case netInterestIncome
    case interestIncome
    case interestExpense
    case nonInterestIncome
    case otherNonOperatingIncome
    case depreciation
    case depreciationAndAmortization
    case incomeBeforeTax
    case incomeTaxExpense
    case interestAndDebtExpense
    case netIncomeFromContinuingOperations
    case comprehensiveIncomeNetOfTax
    case ebit
    case ebitda
    case netIncome
  }
}
