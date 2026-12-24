//
//  InsiderTransactionsTests.swift
//
//  INSIDER_TRANSACTIONS request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=INSIDER_TRANSACTIONS&symbol=IBM&apikey=demo (fetched 2026-11-23).
//  The full response is 3,685 transactions (2026-09-30 back to 2013-05-29); trimmed to 22 in original order: the
//  first 15, the first of each code, a fractional-share transaction and the last 3.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct InsiderTransactionsTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> [InsiderTransaction] {
    let data = try Bundle.module.mockData(forResource: "InsiderTransactionsIBM", withExtension: "json", subdirectory: "TestData")
    return try InsiderTransactionsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func fromIsOmittedByDefault() throws {
    #expect(try queryItems(InsiderTransactionsRequest(symbol: "IBM").url) == ["function": "INSIDER_TRANSACTIONS", "symbol": "IBM"])
  }

  @Test func fromIsSent() throws {
    let items = try queryItems(InsiderTransactionsRequest(symbol: "IBM", from: MarketDay("2026-03-01")).url)
    #expect(items == ["function": "INSIDER_TRANSACTIONS", "symbol": "IBM", "from": "2026-03-01"])
  }

  // MARK: - Decoding

  @Test func decodesTransactions() throws {
    let transactions = try decodeFixture()
    #expect(transactions.count == 22)
    let first = try #require(transactions.first)
    #expect(first.transactionDate == MarketDay("2026-09-30"))
    #expect(first.ticker == "IBM")
    #expect(first.executive == "MIEBACH, MICHAEL")
    #expect(first.executiveTitle == "Director")
    #expect(first.securityType == "Promised Fee Share")
    #expect(first.transactionCode == .grant)
    #expect(first.shares == 415)
    #expect(first.sharePrice == Decimal(string: "219.93"))
    #expect(first.value == Decimal(string: "91270.95"))

    let last = try #require(transactions.last)
    #expect(last.transactionDate == MarketDay("2013-05-29"))
    #expect(last.executive == "KELLY, JOHN E III")
    #expect(last.transactionCode == .gift)
    #expect(last.sharePrice == 0)
  }

  @Test func everyDocumentedCodeDecodes() throws {
    let codes = try Set(decodeFixture().map(\.transactionCode))
    #expect(codes == [.grant, .paymentOfExercisePriceOrTax, .gift, .discretionary, .other, .exerciseOrConversion, .purchase, .sale])
  }

  @Test func fractionalSharesAreExact() throws {
    let fractional = try #require(decodeFixture().first { $0.transactionDate == MarketDay("2026-08-27") && $0.shares != $0.shares.rounded })
    #expect(fractional.shares == Decimal(string: "8375.5601"))
  }

  @Test func newestFirst() throws {
    let dates = try decodeFixture().map(\.transactionDate)
    #expect(dates == dates.sorted(by: >))
  }

  @Test func typesFollowTheCurrencyRule() throws {
    let transaction = try #require(decodeFixture().first)
    let _: [Decimal] = [transaction.shares, transaction.sharePrice, transaction.value]
  }

  // MARK: - Codes

  @Test func codeClassification() {
    #expect(InsiderTransactionCode.allCases.filter(\.isOpenMarketTrade) == [.purchase, .sale])
    #expect(Set(InsiderTransactionCode.allCases.filter(\.isEquityCompensation)) == [.grant, .exerciseOrConversion, .paymentOfExercisePriceOrTax])
  }

  @Test func allSECCodesDecode() throws {
    #expect(InsiderTransactionCode.allCases.count == 20)
    for code in InsiderTransactionCode.allCases {
      #expect(try JSONDecoder().decode(InsiderTransactionCode.self, from: JSONEncoder().encode(code.rawValue)) == code)
    }
  }

  private static let fields: [String: String] = [
    "transaction_date": "2026-09-30", "ticker": "IBM", "executive": "MIEBACH, MICHAEL", "executive_title": "Director",
    "security_type": "Promised Fee Share", "acquisition_or_disposal": "A", "shares": "415.0", "share_price": "219.93",
  ]

  @Test(arguments: [("acquisition_or_disposal", "B"), ("acquisition_or_disposal", "a"), ("acquisition_or_disposal", "Acquisition"),
                    ("shares", "415 shares"), ("share_price", "$219.93"), ("share_price", ""), ("transaction_date", "09/30/2026")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = Self.fields
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(InsiderTransaction.self, from: data) }
  }

  @Test func roundTrips() throws {
    let transactions = try decodeFixture()
    #expect(try JSONDecoder().decode([InsiderTransaction].self, from: JSONEncoder().encode(transactions)) == transactions)
  }

  // MARK: - Client

  @Test func clientSendsFromAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "InsiderTransactionsIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let transactions = try await api.insiderTransactions(symbol: "IBM", from: MarketDay("2013-01-01"))
    #expect(transactions.count == 22)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "INSIDER_TRANSACTIONS")
    #expect(items["from"] == "2013-01-01")
    #expect(items["apikey"] == "demo")
  }
}

private extension Decimal {
  var rounded: Decimal {
    var value = self, result = Decimal()
    NSDecimalRound(&result, &value, 0, .plain)
    return result
  }
}
