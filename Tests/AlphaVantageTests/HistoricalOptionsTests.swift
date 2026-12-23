//
//  HistoricalOptionsTests.swift
//
//  HISTORICAL_OPTIONS request, decoding and client. Unlike REALTIME_OPTIONS, the demo data is real.
//  Fixtures (fetched 2026-11-23), trimmed to the first contracts plus the last 4:
//    HistoricalOptionsLatest:    https://www.alphavantage.co/query?function=HISTORICAL_OPTIONS&symbol=IBM&apikey=demo
//                                (2,090 contracts, 19 expirations, date 2026-11-23)
//    HistoricalOptions20171115:  ...&date=2017-11-15 (998 contracts, 14 expirations)
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct HistoricalOptionsTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decode(_ fixture: String) throws -> [OptionContract] {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try HistoricalOptionsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  private static let fixtures = ["HistoricalOptionsLatest", "HistoricalOptions20171115"]

  // MARK: - Request

  @Test func optionalParametersAreOmittedByDefault() throws {
    #expect(try queryItems(HistoricalOptionsRequest(symbol: "IBM").url) == ["function": "HISTORICAL_OPTIONS", "symbol": "IBM"])
  }

  @Test func allParameters() throws {
    let request = try HistoricalOptionsRequest(symbol: "IBM", date: MarketDay("2017-11-15"), contract: "IBM171117C00075000",
                                               expiration: MarketDay("2017-11-17"))
    #expect(try queryItems(request.url) == [
      "function": "HISTORICAL_OPTIONS", "symbol": "IBM", "date": "2017-11-15",
      "contract": "IBM171117C00075000", "expiration": "2017-11-17",
    ])
  }

  @Test func acceptsEarliestDate() throws {
    let items = try queryItems(HistoricalOptionsRequest(symbol: "IBM", date: MarketDay("2008-01-01")).url)
    #expect(items["date"] == "2008-01-01")
  }

  @Test(arguments: ["2007-12-31", "1999-01-04"])
  func rejectsDatesBefore2008(date: String) throws {
    let day = try #require(MarketDay(date))
    #expect(throws: AlphaVantageError.self) { try HistoricalOptionsRequest(symbol: "IBM", date: day) }
  }

  @Test(arguments: ["", "  "])
  func rejectsEmptyContract(contract: String) {
    #expect(throws: AlphaVantageError.self) { try HistoricalOptionsRequest(symbol: "IBM", contract: contract) }
  }

  // MARK: - Decoding

  @Test func decodesLatestSession() throws {
    let contracts = try decode("HistoricalOptionsLatest")
    #expect(contracts.count == 16)
    let first = try #require(contracts.first)
    #expect(first.contractID == "IBM261127C00120000")
    #expect(first.expiration == MarketDay("2026-11-27"))
    #expect(first.strike == 120)
    #expect(first.type == .call)
    #expect(first.last == Decimal(string: "111.5"))
    #expect(first.mark == Decimal(string: "113.55"))
    #expect(first.bid == 112)
    #expect(first.ask == Decimal(string: "115.1"))
    #expect(first.volume == 132)
    #expect(first.openInterest == 0)
    #expect(first.date == MarketDay("2026-11-23"))
    #expect(first.impliedVolatility == 3.20504)
    #expect(first.delta == 0.98409)

    let last = try #require(contracts.last)
    #expect(last.contractID == "IBM290119P00380000")
    #expect(last.type == .put)
    #expect(last.delta == -0.60041)
    #expect(last.rho == -6.2264)
  }

  @Test func decodesPastDate() throws {
    let contracts = try decode("HistoricalOptions20171115")
    #expect(contracts.allSatisfy { $0.date == MarketDay("2017-11-15") })
    let first = try #require(contracts.first)
    #expect(first.contractID == "IBM171117C00075000")
    #expect(first.last == Decimal(string: "38.35"))
    #expect(first.impliedVolatility == 4.2099)
    #expect(contracts.last?.expiration == MarketDay("2020-01-17"))
  }

  @Test(arguments: fixtures)
  func everyContractHasGreeks(fixture: String) throws {
    for contract in try decode(fixture) {
      #expect(contract.impliedVolatility != nil && contract.delta != nil && contract.gamma != nil, "\(contract.contractID)")
      #expect(contract.theta != nil && contract.vega != nil && contract.rho != nil, "\(contract.contractID)")
    }
  }

  @Test(arguments: fixtures)
  func sortedByExpirationThenStrike(fixture: String) throws {
    let keys = try decode(fixture).map { ($0.expiration, $0.strike) }
    #expect(zip(keys, keys.dropFirst()).allSatisfy { $0 <= $1 })
  }

  @Test(arguments: fixtures)
  func callsHavePositiveAndPutsNegativeDelta(fixture: String) throws {
    for contract in try decode(fixture) {
      let delta = try #require(contract.delta)
      #expect(contract.type == .call ? delta >= 0 : delta <= 0, "\(contract.contractID)")
    }
  }

  @Test func contractIDEncodesExpirationTypeAndStrike() throws {
    // OCC IDs: symbol, YYMMDD, C/P, strike × 1000 in 8 digits.
    for contract in try decode("HistoricalOptionsLatest") + decode("HistoricalOptions20171115") {
      let id = contract.contractID
      let expiry = String(id.dropFirst(contract.symbol.count).prefix(6))
      let year = try #require(Int(expiry.prefix(2))) + 2000, month = try #require(Int(expiry.dropFirst(2).prefix(2))), day = try #require(Int(expiry.suffix(2)))
      #expect(MarketDay(year: year, month: month, day: day) == contract.expiration, "\(id)")
      #expect(id.dropFirst(contract.symbol.count + 6).first == (contract.type == .call ? "C" : "P"), "\(id)")
      #expect(try #require(Decimal(string: String(id.suffix(8)))) / 1000 == contract.strike, "\(id)")
    }
  }

  // MARK: - Client

  @Test func clientSendsDateAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "HistoricalOptions20171115", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let contracts = try await api.historicalOptions(symbol: "IBM", date: MarketDay("2017-11-15"))
    #expect(contracts.count == 12)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "HISTORICAL_OPTIONS")
    #expect(items["date"] == "2017-11-15")
    #expect(items["apikey"] == "demo")
  }

  @Test func clientRejectsEarlyDateWithoutSending() async {
    let api = AlphaVantage.mocked(testIdentifier: UUID().uuidString)
    await #expect(throws: AlphaVantageError.self) {
      _ = try await api.historicalOptions(symbol: "IBM", date: MarketDay("2007-06-01"))
    }
  }
}
