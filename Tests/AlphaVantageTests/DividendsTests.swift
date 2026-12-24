//
//  DividendsTests.swift
//
//  DIVIDENDS request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=DIVIDENDS&symbol=IBM&apikey=demo (fetched 2026-12-18), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct DividendsTests {
  private static let fields = [
    "ex_dividend_date": "2026-11-10",
    "declaration_date": "2026-10-21",
    "record_date": "2026-11-10",
    "payment_date": "2026-12-10",
    "amount": "1.69",
  ]

  private func fixtureData() throws -> Data {
    try Bundle.module.mockData(forResource: "DividendsIBM", withExtension: "json", subdirectory: "TestData")
  }

  private func decodeFixture() throws -> Dividends {
    try DividendsRequest(symbol: "IBM").responseDataTransformer(fixtureData())
  }

  private func decode(_ fields: [String: String]) throws -> Dividend {
    try JSONDecoder().decode(Dividend.self, from: JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: DividendsRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "DIVIDENDS"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesLatestDividend() throws {
    let history = try decodeFixture()
    #expect(history.symbol == "IBM")
    #expect(history.dividends.count == 112)
    let latest = try #require(history.dividends.first)
    #expect(latest.exDividendDate == MarketDay("2026-11-10"))
    #expect(latest.declarationDate == MarketDay("2026-10-21"))
    #expect(latest.recordDate == MarketDay("2026-11-10"))
    #expect(latest.paymentDate == MarketDay("2026-12-10"))
    #expect(latest.amount == Decimal(string: "1.69"))
  }

  @Test func olderDividendsHaveOnlyTheExDividendDate() throws {
    let oldest = try #require(decodeFixture().dividends.last)
    #expect(try oldest == Dividend(exDividendDate: #require(MarketDay("1999-02-08")), declarationDate: nil, recordDate: nil,
                                   paymentDate: nil, amount: #require(Decimal(string: "0.22"))))
  }

  @Test(arguments: ["declaration_date", "record_date", "payment_date"], ["None", "n/a", "-", "", nil])
  func unavailableDatesAreNil(field: String, placeholder: String?) throws {
    var fields = Self.fields
    fields[field] = placeholder
    let dividend = try decode(fields)
    #expect((dividend.declarationDate == nil) == (field == "declaration_date"))
    #expect((dividend.recordDate == nil) == (field == "record_date"))
    #expect((dividend.paymentDate == nil) == (field == "payment_date"))
  }

  @Test(arguments: ["ex_dividend_date", "amount"], ["None", "", nil])
  func requiredFieldsFailDecodingWhenUnavailable(field: String, value: String?) {
    var fields = Self.fields
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test(arguments: [("ex_dividend_date", "2026-02-30"), ("declaration_date", "10/21/2026"), ("payment_date", "soon"), ("amount", "1.69USD")])
  func malformedValuesFailDecoding(field: String, value: String) {
    var fields = Self.fields
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test func noDividendsIsAnEmptyList() throws {
    let history = try DividendsRequest(symbol: "X").responseDataTransformer(Data(#"{"symbol": "X", "data": []}"#.utf8))
    #expect(history.dividends.isEmpty)
  }

  @Test func emptyObjectFailsDecoding() {
    #expect(throws: DecodingError.self) { try DividendsRequest(symbol: "X").responseDataTransformer(Data("{}".utf8)) }
  }

  @Test func roundTripsInAlphaVantageShape() throws {
    let history = try decodeFixture()
    #expect(try JSONDecoder().decode(Dividends.self, from: JSONEncoder().encode(history)) == history)
    let oldest = try JSONEncoder().encode(#require(history.dividends.last))
    #expect(try JSONDecoder().decode([String: String].self, from: oldest) == [
      "ex_dividend_date": "1999-02-08", "declaration_date": "None", "record_date": "None", "payment_date": "None", "amount": "0.22",
    ])
  }

  @Test func clientFetchesDividends() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "DividendsIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let history = try await AlphaVantage.mocked(testIdentifier: testIdentifier).dividends(symbol: "IBM")
    #expect(history.dividends.count == 112)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "DIVIDENDS")))
    #expect(items.contains(URLQueryItem(name: "symbol", value: "IBM")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
