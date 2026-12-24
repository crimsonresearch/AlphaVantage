//
//  PoliticianMetadataTests.swift
//
//  Fixture: https://www.alphavantage.co/query?function=POLITICIAN_METADATA&apikey=demo (fetched 2026-12-23; 1,147
//  politicians), trimmed to four: a house member, a senator who served in the house, a Libertarian and an independent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct PoliticianMetadataTests {
  private static func decode() throws -> [Politician] {
    try PoliticianMetadataRequest().responseDataTransformer(
      Bundle.module.mockData(forResource: "PoliticianMetadata", withExtension: "json", subdirectory: "TestData")
    )
  }

  @Test func requestMatchesDemoURL() throws {
    let items = try URLComponents(url: PoliticianMetadataRequest().url, resolvingAgainstBaseURL: false)?.queryItems
    #expect(items == [URLQueryItem(name: "function", value: "POLITICIAN_METADATA")])
  }

  @Test func decodesFixture() throws {
    let politicians = try Self.decode()
    #expect(politicians.map(\.bioguideID) == ["B001314", "S001150", "A000367", "K000383"])
    #expect(politicians.map(\.party) == ["R", "D", "Libertarian", "I"])

    let bean = politicians[0]
    #expect(bean.displayName == "Aaron Bean")
    #expect(bean.aliases == ["aaron bean", "aaron paul bean", "aaron p bean", "a bean"])
    #expect(bean.chamber == .house)
    #expect(bean.state == "FL")
    #expect(bean.district == "4")
    #expect(try bean.terms.first == Politician.Term(chamber: .house, state: "FL", district: "4", startDate: #require(MarketDay("2025-01-03")),
                                                    endDate: #require(MarketDay("2027-01-03"))))

    let schiff = politicians[1]
    #expect(schiff.chamber == .senate)
    #expect(schiff.district == nil)
    #expect(schiff.terms.count == 14)
    #expect(schiff.terms.first?.chamber == .senate)
    #expect(schiff.terms.first?.district == nil)
    #expect(schiff.terms.last?.chamber == .house)
    #expect(schiff.terms.last?.district == "27")
    #expect(schiff.terms.last?.startDate == MarketDay("2001-01-03"))
  }

  @Test func encodesInAlphaVantageShape() throws {
    let politicians = try Self.decode()
    let data = try JSONEncoder().encode(politicians[1])
    let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    #expect(object["chamber"] as? String == "senate")
    #expect(object["district"] is NSNull)
    #expect(object["bioguide_id"] as? String == "S001150")
    #expect(try JSONDecoder().decode([Politician].self, from: JSONEncoder().encode(politicians)) == politicians)
  }

  private static let valid = """
  {"bioguide_id": "X000001", "display_name": "X", "aliases": [], "chamber": "house", "state": "TX", "district": "1",
   "party": "R", "terms": [{"chamber": "house", "state": "TX", "district": "1", "start_date": "2025-01-03",
   "end_date": "2027-01-03"}]}
  """

  @Test func validTemplateDecodes() throws {
    _ = try JSONDecoder().decode(Politician.self, from: Data(Self.valid.utf8))
  }

  @Test(arguments: [
    ("\"chamber\": \"house\", \"state\": \"TX\", \"district\": \"1\",\n \"party\"", "\"chamber\": \"assembly\", \"state\": \"TX\", \"district\": \"1\",\n \"party\""),
    ("\"start_date\": \"2025-01-03\"", "\"start_date\": \"2025-13-03\""),
    ("\"end_date\": \"2027-01-03\"", "\"end_date\": null"),
    ("\"bioguide_id\": \"X000001\", ", ""),
    ("\"party\": \"R\",", ""),
    ("\"aliases\": []", "\"aliases\": null"),
  ])
  func malformedPoliticianFails(old: String, new: String) {
    #expect(Self.valid.contains(old))
    let json = Self.valid.replacingOccurrences(of: old, with: new)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(Politician.self, from: Data(json.utf8)) }
  }

  @Test func missingPoliticiansKeyFails() {
    #expect(throws: DecodingError.self) { try PoliticianMetadataRequest().responseDataTransformer(Data("{}".utf8)) }
  }

  @Test func clientFetchesPoliticians() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "PoliticianMetadata", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let politicians = try await AlphaVantage.mocked(testIdentifier: identifier).politicianMetadata()
    #expect(politicians.count == 4)
    #expect(captured.withLock { $0 }?.query == "function=POLITICIAN_METADATA&apikey=demo")
  }
}
