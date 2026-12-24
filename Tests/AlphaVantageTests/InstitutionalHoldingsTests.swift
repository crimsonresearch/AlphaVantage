//
//  InstitutionalHoldingsTests.swift
//
//  INSTITUTIONAL_HOLDINGS request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=INSTITUTIONAL_HOLDINGS&symbol=IBM&apikey=demo (fetched 2026-11-23).
//  The full response has 3,937 holders; trimmed to 18 in original order: the first 10, the first of each change
//  type, the first of each older report date and the last 3. The summary fields are kept as sent, so they describe
//  all 3,937 holders, not the trimmed list.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct InstitutionalHoldingsTests {
  private func decodeFixture() throws -> InstitutionalHoldings {
    let data = try Bundle.module.mockData(forResource: "InstitutionalHoldingsIBM", withExtension: "json", subdirectory: "TestData")
    return try InstitutionalHoldingsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: InstitutionalHoldingsRequest(symbol: "IBM").url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "INSTITUTIONAL_HOLDINGS"), URLQueryItem(name: "symbol", value: "IBM")])
  }

  @Test func decodesSummary() throws {
    let holdings = try decodeFixture()
    #expect(holdings.symbol == "IBM")
    #expect(holdings.totalHolders == 3937)
    #expect(holdings.totalShares == 698016770)
    #expect(holdings.increased == .init(holders: 1684, shares: 27714743))
    #expect(holdings.decreased == .init(holders: 1848, shares: 41233775))
    #expect(holdings.unchanged == .init(holders: 405, shares: 629068252))
    #expect(holdings.ownershipPercentage == 74)
  }

  @Test func summaryGroupsAddUp() throws {
    let holdings = try decodeFixture()
    #expect(holdings.increased.holders + holdings.decreased.holders + holdings.unchanged.holders == holdings.totalHolders)
  }

  @Test func decodesLargestHolder() throws {
    let vanguard = try #require(decodeFixture().holdings.first)
    #expect(vanguard.holderName == "VANGUARD GROUP INC")
    #expect(vanguard.sharesHeld == 97216131)
    #expect(vanguard.sharesChanged == 1439824)
    #expect(vanguard.sharesChangedPercentage == 1.5)
    #expect(vanguard.changeType == .increased)
    #expect(vanguard.lastReported == MarketDay("2025-12-31"))
  }

  @Test func decodesEveryChangeType() throws {
    let holdings = try decodeFixture().holdings
    #expect(Set(holdings.map(\.changeType)) == Set(InstitutionalHolding.ChangeType.allCases))
  }

  @Test func changeTypesAreConsistent() throws {
    for holding in try decodeFixture().holdings {
      switch holding.changeType {
      case .initiated:
        #expect(holding.sharesChangedPercentage == nil, "\(holding.holderName)")
        #expect(holding.sharesChanged == holding.sharesHeld, "\(holding.holderName)")
      case .soldOut:
        #expect(holding.sharesHeld == 0 && holding.sharesChanged < 0, "\(holding.holderName)")
        #expect(holding.sharesChangedPercentage == -100, "\(holding.holderName)")
      case .increased:
        #expect(holding.sharesChanged > 0, "\(holding.holderName)")
      case .decreased:
        #expect(holding.sharesChanged < 0, "\(holding.holderName)")
      case .unchanged:
        #expect(holding.sharesChanged == 0 && holding.sharesChangedPercentage == 0, "\(holding.holderName)")
      }
    }
  }

  @Test func mostSharesFirst() throws {
    let shares = try decodeFixture().holdings.map(\.sharesHeld)
    #expect(shares == shares.sorted(by: >))
  }

  @Test func coversEveryReportDate() throws {
    let dates = try Set(decodeFixture().holdings.map(\.lastReported))
    #expect(dates == Set(["2026-09-30", "2026-06-30", "2026-03-31", "2025-12-31"].compactMap { MarketDay($0) }))
  }

  private static let fields: [String: String] = [
    "holder_name": "X", "shares_held": "100", "shares_changed": "10", "shares_changed_percentage": "11.11%",
    "change_type": "increased", "last_reported": "2026-09-30",
  ]

  @Test(arguments: [("shares_changed_percentage", "11.11"), ("shares_changed_percentage", "N/A"), ("shares_changed_percentage", ""),
                    ("shares_held", "100.5"), ("shares_changed", "+10x"), ("change_type", "new"), ("change_type", "sold_out"),
                    ("last_reported", "2026-Q3")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = Self.fields
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(InstitutionalHolding.self, from: data) }
  }

  @Test func malformedOwnershipPercentageFailsDecoding() throws {
    let data = try Bundle.module.mockData(forResource: "InstitutionalHoldingsIBM", withExtension: "json", subdirectory: "TestData")
    var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    object["total_institutional_ownership_percentage"] = "74"
    let changed = try JSONSerialization.data(withJSONObject: object)
    #expect(throws: DecodingError.self) { try InstitutionalHoldingsRequest(symbol: "IBM").responseDataTransformer(changed) }
  }

  @Test func roundTripsIncludingNotApplicable() throws {
    let holdings = try decodeFixture()
    let encoded = try JSONEncoder().encode(holdings)
    #expect(try JSONDecoder().decode(InstitutionalHoldings.self, from: encoded) == holdings)
    #expect(try #require(String(data: encoded, encoding: .utf8)).contains(#""shares_changed_percentage":"n\/a""#))
  }

  @Test func clientFetchesHoldings() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "InstitutionalHoldingsIBM", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let holdings = try await api.institutionalHoldings(symbol: "IBM")
    #expect(holdings.holdings.count == 18)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "INSTITUTIONAL_HOLDINGS")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}
