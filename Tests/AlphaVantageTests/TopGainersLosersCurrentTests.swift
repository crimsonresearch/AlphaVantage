//
//  TopGainersLosersCurrentTests.swift
//
//  TOP_GAINERS_LOSERS entitlement parameter and a current response.
//  Fixture: https://www.alphavantage.co/query?function=TOP_GAINERS_LOSERS&apikey=demo (2026-11-23), full response.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct TopGainersLosersCurrentTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture() throws -> TopGainersLosers {
    let data = try Bundle.module.mockData(forResource: "TopGainersLosersCurrent", withExtension: "json", subdirectory: "TestData")
    return try TopGainersLosersRequest().responseDataTransformer(data)
  }

  @Test func entitlementIsOmittedByDefault() throws {
    #expect(try queryItems(TopGainersLosersRequest().url) == ["function": "TOP_GAINERS_LOSERS"])
  }

  @Test(arguments: Entitlement.allCases)
  func entitlementIsSent(entitlement: Entitlement) throws {
    #expect(try queryItems(TopGainersLosersRequest(entitlement: entitlement).url)
      == ["function": "TOP_GAINERS_LOSERS", "entitlement": entitlement.rawValue])
  }

  @Test func decodesCurrentResponse() throws {
    let movers = try decodeFixture()
    #expect(movers.metadata == "Top gainers, losers, and most actively traded US tickers")
    // 16:15:59 US/Eastern on 2026-11-23 is EST (UTC-5).
    #expect(movers.lastUpdated == ISO8601DateFormatter().date(from: "2026-11-23T21:15:59Z"))
    #expect(movers.gainers.count == 20)
    #expect(movers.losers.count == 20)
    #expect(movers.mostActivelyTraded.count == 20)

    let gainer = try #require(movers.gainers.first)
    #expect(gainer.ticker == "WETO")
    #expect(gainer.price == Decimal(string: "0.5385"))
    #expect(gainer.changeAmount == Decimal(string: "0.3801"))
    #expect(gainer.changePercentage == 239.9621)
    #expect(gainer.volume == 295238045)

    let active = try #require(movers.mostActivelyTraded.first)
    #expect(active.ticker == "NVDA")
    #expect(active.volume == 772530090)
  }

  @Test func listsAreOrderedAndSigned() throws {
    let movers = try decodeFixture()
    let gains = movers.gainers.map(\.changePercentage)
    let losses = movers.losers.map(\.changePercentage)
    #expect(gains == gains.sorted(by: >))
    #expect(losses == losses.sorted())
    #expect(gains.allSatisfy { $0 > 0 } && movers.gainers.allSatisfy { $0.changeAmount > 0 })
    #expect(losses.allSatisfy { $0 < 0 } && movers.losers.allSatisfy { $0.changeAmount < 0 })
    let volumes = movers.mostActivelyTraded.map(\.volume)
    #expect(volumes == volumes.sorted(by: >))
  }

  private static func decode(lastUpdated: String) throws -> TopGainersLosers {
    let body = ["metadata": "", "last_updated": lastUpdated, "top_gainers": [], "top_losers": [],
                "most_actively_traded": []] as [String: Any]
    return try JSONDecoder().decode(TopGainersLosers.self, from: JSONSerialization.data(withJSONObject: body))
  }

  @Test func lastUpdatedUsesTheNamedZone() throws {
    // The 2023 fixture: 2023-11-17 16:15:59 US/Eastern, also EST.
    let old = try TopGainersLosersRequest().responseDataTransformer(
      Bundle.module.mockData(forResource: "TopGainersLosers", withExtension: "json", subdirectory: "TestData")
    )
    #expect(old.lastUpdated == ISO8601DateFormatter().date(from: "2023-11-17T21:15:59Z"))
    #expect(try Self.decode(lastUpdated: "2026-11-23 16:15 UTC").lastUpdated == ISO8601DateFormatter().date(from: "2026-11-23T16:15:00Z"))
  }

  @Test func lastUpdatedFollowsDaylightSaving() throws {
    // July is EDT (UTC-4).
    #expect(try Self.decode(lastUpdated: "2026-07-01 16:15:59 US/Eastern").lastUpdated
      == ISO8601DateFormatter().date(from: "2026-07-01T20:15:59Z"))
  }

  @Test(arguments: ["2026-11-23 16:15:59", "2026-11-23 16:15:59 Mars/Olympus", "2026-11-23", "2026-11-23 US/Eastern",
                    "2026-11-23T16:15:59 US/Eastern", "2026-13-23 16:15:59 US/Eastern", "2026-11-23 16:15:59  US/Eastern", ""])
  func malformedLastUpdatedFailsDecoding(value: String) {
    #expect(throws: DecodingError.self) { try Self.decode(lastUpdated: value) }
  }

  @Test func lastUpdatedRoundTripsAsUTC() throws {
    let movers = try Self.decode(lastUpdated: "2026-11-23 16:15:59 US/Eastern")
    let object = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(movers)) as? [String: Any])
    #expect(object["last_updated"] as? String == "2026-11-23 21:15:59 UTC")
    #expect(try JSONDecoder().decode(TopGainersLosers.self, from: JSONEncoder().encode(movers)) == movers)
  }

  @Test func clientSendsEntitlement() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "TopGainersLosersCurrent", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let movers = try await api.topGainersLosers(entitlement: .delayed)
    #expect(movers.gainers.count == 20)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["entitlement"] == "delayed")
    #expect(items["apikey"] == "demo")
  }
}
