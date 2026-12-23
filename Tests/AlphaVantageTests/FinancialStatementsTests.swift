//
//  FinancialStatementsTests.swift
//
//  INCOME_STATEMENT, BALANCE_SHEET and CASH_FLOW requests, decoding and client.
//  Fixtures: https://www.alphavantage.co/query?function=<FUNCTION>&symbol=IBM&apikey=demo (fetched 2026-12-18).
//  The full responses have 20 annual and 81 quarterly reports; trimmed to the latest 2 and the oldest annual
//  reports, and the latest 4 and the oldest quarterly reports. Each report is as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct FinancialStatementsTests {
  private struct RawStatements: Decodable {
    let annualReports: [[String: String]]
    let quarterlyReports: [[String: String]]
  }

  private func fixtureData(_ name: String) throws -> Data {
    try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
  }

  private func fields(_ name: String) throws -> [String: String] {
    try #require(JSONDecoder().decode(RawStatements.self, from: fixtureData(name)).annualReports.first)
  }

  private func decode<Report: Decodable>(_: Report.Type, _ fields: [String: String]) throws -> Report {
    try JSONDecoder().decode(Report.self, from: JSONEncoder().encode(fields))
  }

  private func queryItems(_ url: URL?) -> [URLQueryItem] {
    url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.queryItems } ?? []
  }

  // MARK: - Requests

  @Test func requestURLs() throws {
    let symbol = URLQueryItem(name: "symbol", value: "IBM")
    #expect(try queryItems(IncomeStatementRequest(symbol: "IBM").url) == [URLQueryItem(name: "function", value: "INCOME_STATEMENT"), symbol])
    #expect(try queryItems(BalanceSheetRequest(symbol: "IBM").url) == [URLQueryItem(name: "function", value: "BALANCE_SHEET"), symbol])
    #expect(try queryItems(CashFlowRequest(symbol: "IBM").url) == [URLQueryItem(name: "function", value: "CASH_FLOW"), symbol])
  }

  // MARK: - Decoding

  @Test func decodesIncomeStatement() throws {
    let statements = try IncomeStatementRequest(symbol: "IBM").responseDataTransformer(fixtureData("IncomeStatementIBM"))
    #expect(statements.symbol == "IBM")
    #expect(statements.annualReports.count == 3)
    #expect(statements.quarterlyReports.count == 5)
    #expect(statements.quarterlyReports.first?.fiscalDateEnding == MarketDay("2026-09-30"))
    let latest = try #require(statements.annualReports.first)
    #expect(latest.fiscalDateEnding == MarketDay("2025-12-31"))
    #expect(latest.reportedCurrency == "USD")
    #expect(latest.totalRevenue == Decimal(67536000000))
    #expect(latest.costOfGoodsAndServicesSold == Decimal(28239000000))
    #expect(latest.incomeTaxExpense == Decimal(-242000000))
    #expect(latest.netIncome == Decimal(10593000000))
    #expect(latest.depreciation == nil)
  }

  @Test func decodesBalanceSheet() throws {
    let statements = try BalanceSheetRequest(symbol: "IBM").responseDataTransformer(fixtureData("BalanceSheetIBM"))
    #expect(statements.annualReports.count == 3)
    #expect(statements.quarterlyReports.count == 5)
    let latest = try #require(statements.annualReports.first)
    #expect(latest.totalAssets == Decimal(151880000000))
    #expect(latest.totalLiabilities == Decimal(119140000000))
    #expect(latest.totalShareholderEquity == Decimal(32648000000))
    #expect(latest.commonStockSharesOutstanding == 948700000)
    #expect(latest.treasuryStock == nil)
  }

  @Test func decodesCashFlow() throws {
    let statements = try CashFlowRequest(symbol: "IBM").responseDataTransformer(fixtureData("CashFlowIBM"))
    #expect(statements.annualReports.count == 3)
    #expect(statements.quarterlyReports.count == 5)
    let latest = try #require(statements.annualReports.first)
    #expect(latest.operatingCashFlow == Decimal(13193000000))
    #expect(latest.cashFlowFromInvestment == Decimal(-10302000000))
    #expect(latest.cashFlowFromFinancing == Decimal(-3829000000))
    #expect(latest.capitalExpenditures == Decimal(1091000000))
    #expect(latest.profitLoss == nil)
  }

  // MARK: - Every report type

  /// Encoding each report gives back exactly what was sent, and so does a report with a different number in every
  /// field, which catches a mismapped key among those IBM reports as `None`.
  private func checkFieldMapping<Report: Codable & Hashable & Sendable>(_: Report.Type, fixture: String) throws {
    let data = try fixtureData(fixture)
    let sent = try JSONDecoder().decode(RawStatements.self, from: data)
    let statements = try JSONDecoder().decode(FinancialStatements<Report>.self, from: data)
    let encoded = try JSONEncoder().encode(statements)
    let resent = try JSONDecoder().decode(RawStatements.self, from: encoded)
    #expect(resent.annualReports == sent.annualReports)
    #expect(resent.quarterlyReports == sent.quarterlyReports)
    #expect(try JSONDecoder().decode(FinancialStatements<Report>.self, from: encoded) == statements)

    var numbered = try fields(fixture)
    for (index, key) in numbered.keys.sorted().enumerated() where !["fiscalDateEnding", "reportedCurrency"].contains(key) {
      numbered[key] = String(1000 + index)
    }
    let report = try decode(Report.self, numbered)
    #expect(try JSONDecoder().decode([String: String].self, from: JSONEncoder().encode(report)) == numbered)
  }

  @Test func everyFieldMapsToItsKey() throws {
    try checkFieldMapping(IncomeStatement.self, fixture: "IncomeStatementIBM")
    try checkFieldMapping(BalanceSheet.self, fixture: "BalanceSheetIBM")
    try checkFieldMapping(CashFlow.self, fixture: "CashFlowIBM")
  }

  private func checkStrictness<Report: Codable & Hashable & Sendable>(_: Report.Type, fixture: String, field: String) throws {
    let fields = try fields(fixture)
    func replacing(_ key: String, _ value: String?) -> [String: String] {
      var changed = fields
      changed[key] = value
      return changed
    }
    let unavailable = try decode(Report.self, replacing(field, "None"))
    for placeholder in ["n/a", "-", "", nil] {
      #expect(try decode(Report.self, replacing(field, placeholder)) == unavailable)
    }
    #expect(throws: DecodingError.self) { try decode(Report.self, replacing(field, "12abc")) }
    #expect(throws: DecodingError.self) { try decode(Report.self, replacing("fiscalDateEnding", "None")) }
    #expect(throws: DecodingError.self) { try decode(Report.self, replacing("fiscalDateEnding", "2025-02-30")) }
    #expect(throws: DecodingError.self) { try decode(Report.self, replacing("fiscalDateEnding", nil)) }
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(FinancialStatements<Report>.self, from: Data("{}".utf8)) }
  }

  @Test func missingValuesAreNilAndMalformedValuesFail() throws {
    try checkStrictness(IncomeStatement.self, fixture: "IncomeStatementIBM", field: "netIncome")
    try checkStrictness(BalanceSheet.self, fixture: "BalanceSheetIBM", field: "commonStockSharesOutstanding")
    try checkStrictness(CashFlow.self, fixture: "CashFlowIBM", field: "operatingCashflow")
  }

  // MARK: - Client

  private func checkClient(
    function: String, fixture: String, call: (AlphaVantage) async throws -> FinancialStatements<some Codable & Hashable & Sendable>
  ) async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: fixture, forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let statements = try await call(.mocked(testIdentifier: testIdentifier))
    #expect(statements.annualReports.count == 3)
    let items = queryItems(captured.withLock { $0 })
    #expect(items.contains(URLQueryItem(name: "function", value: function)))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }

  @Test func clientFetchesStatements() async throws {
    try await checkClient(function: "INCOME_STATEMENT", fixture: "IncomeStatementIBM") { try await $0.incomeStatement(symbol: "IBM") }
    try await checkClient(function: "BALANCE_SHEET", fixture: "BalanceSheetIBM") { try await $0.balanceSheet(symbol: "IBM") }
    try await checkClient(function: "CASH_FLOW", fixture: "CashFlowIBM") { try await $0.cashFlow(symbol: "IBM") }
  }
}
