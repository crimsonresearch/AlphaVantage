//
//  CompanyOverviewTests.swift
//
//  OVERVIEW request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=OVERVIEW&symbol=IBM&apikey=demo (fetched 2026-12-18), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct CompanyOverviewTests {
  private func fixtureFields() throws -> [String: String] {
    let data = try Bundle.module.mockData(forResource: "CompanyOverviewIBM", withExtension: "json", subdirectory: "TestData")
    return try JSONDecoder().decode([String: String].self, from: data)
  }

  private func decode(_ fields: [String: String]) throws -> CompanyOverview {
    try CompanyOverviewRequest(symbol: "IBM").responseDataTransformer(JSONEncoder().encode(fields))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: CompanyOverviewRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "OVERVIEW"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesCompanyInformation() throws {
    let overview = try decode(fixtureFields())
    #expect(overview.symbol == "IBM")
    #expect(overview.assetType == "Common Stock")
    #expect(overview.name == "International Business Machines")
    #expect(overview.description?.hasPrefix("International Business Machines Corporation (IBM)") == true)
    #expect(overview.cik == "51143")
    #expect(overview.currency == "USD")
    #expect(overview.officialSite == "https://www.ibm.com")
    #expect(overview.fiscalYearEnd == "December")
    #expect(overview.latestQuarter == MarketDay("2026-09-30"))
    #expect(overview.dividendDate == MarketDay("2026-12-10"))
    #expect(overview.exDividendDate == MarketDay("2026-11-10"))
  }

  @Test func decodesMetrics() throws {
    let overview = try decode(fixtureFields())
    #expect(overview.marketCapitalization == Decimal(255957631000))
    #expect(overview.eps == Decimal(string: "11.72"))
    #expect(overview.week52High == Decimal(string: "327.83"))
    #expect(overview.week52Low == Decimal(string: "196.41"))
    #expect(overview.day50MovingAverage == Decimal(string: "248.21"))
    #expect(overview.day200MovingAverage == Decimal(string: "245.34"))
    #expect(overview.peRatio == 23.11)
    #expect(overview.dividendYield == 0.0252)
    #expect(overview.percentInstitutions == 64.63)
    #expect(overview.analystRatingStrongBuy == 3)
    #expect(overview.analystRatingHold == 11)
    #expect(overview.sharesOutstanding == 945121000)
  }

  /// Encoding writes every field, so comparing with the response catches a mismapped key.
  @Test func everyFieldMapsToItsKey() throws {
    let fields = try fixtureFields()
    let encoded = try JSONDecoder().decode([String: String].self, from: JSONEncoder().encode(decode(fields)))
    #expect(Set(encoded.keys) == Set(fields.keys))
    for (key, value) in fields {
      let sent = NumberString.decimal(value)
      #expect(encoded[key] == value || (sent != nil && encoded[key].flatMap(NumberString.decimal) == sent), "\(key)")
    }
  }

  @Test(arguments: ["None", "-", ""])
  func unavailableValuesAreNil(placeholder: String) throws {
    let required: Set = ["Symbol", "AssetType", "Name"]
    let fields = try fixtureFields()
    let placeholders = Dictionary(uniqueKeysWithValues: fields.map { ($0, required.contains($0) ? $1 : placeholder) })
    let overview = try decode(placeholders)
    #expect(overview.peRatio == nil)
    #expect(overview.sector == nil)
    #expect(overview.ebitda == nil)
    #expect(overview.sharesFloat == nil)
    #expect(overview.dividendDate == nil)
    #expect(try overview == decode(fields.filter { required.contains($0.key) }))
  }

  @Test(arguments: [("PERatio", "12abc"), ("EBITDA", "1.2.3"), ("SharesOutstanding", "1.5"), ("AnalystRatingBuy", "ten"),
                    ("LatestQuarter", "2026-02-30")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = try fixtureFields()
    fields[field] = value
    #expect(throws: DecodingError.self) { try decode(fields) }
  }

  @Test func unknownSymbolFailsDecoding() {
    #expect(throws: DecodingError.self) { try decode([:]) }
  }

  @Test func roundTripsIncludingMissingAndSmallValues() throws {
    var fields = try fixtureFields()
    fields["DividendDate"] = "None"
    fields["ProfitMargin"] = "-0.00001"
    let overview = try decode(fields)
    #expect(overview.profitMargin == -0.00001)
    #expect(try JSONDecoder().decode(CompanyOverview.self, from: JSONEncoder().encode(overview)) == overview)
  }

  @Test func clientFetchesOverview() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "CompanyOverviewIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let overview = try await AlphaVantage.mocked(testIdentifier: testIdentifier).companyOverview(symbol: "IBM")
    #expect(overview.symbol == "IBM")
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "OVERVIEW")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
