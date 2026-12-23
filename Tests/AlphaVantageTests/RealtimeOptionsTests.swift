//
//  RealtimeOptionsTests.swift
//
//  REALTIME_OPTIONS request, decoding and client. Premium; Alpha Vantage labels all demo data illustrative.
//  Fixtures (2026-11-23), from https://www.alphavantage.co/query?function=REALTIME_OPTIONS&symbol=IBM&apikey=demo :
//    RealtimeOptionsContract:    &require_greeks=true&contract=IBM270115C00390000, as fetched.
//    RealtimeOptionsSampleChain: &require_greeks=true, as fetched; its dates (2099-99-99) are impossible.
//    RealtimeOptionsChain:       the plain chain, with only those impossible dates replaced (2099-12-18, 2049-12-17).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct RealtimeOptionsTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decode(_ fixture: String) throws -> [OptionContract] {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try RealtimeOptionsRequest(symbol: "IBM").responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func optionalParametersAreOmittedByDefault() throws {
    #expect(try queryItems(RealtimeOptionsRequest(symbol: "IBM").url) == ["function": "REALTIME_OPTIONS", "symbol": "IBM"])
  }

  @Test func allParameters() throws {
    let request = try RealtimeOptionsRequest(symbol: "IBM", requireGreeks: true, contract: " IBM270115C00390000 ",
                                             expiration: MarketDay(year: 2027, month: 1, day: 15))
    #expect(try queryItems(request.url) == [
      "function": "REALTIME_OPTIONS", "symbol": "IBM", "require_greeks": "true",
      "contract": "IBM270115C00390000", "expiration": "2027-01-15",
    ])
  }

  @Test func requireGreeksFalseIsSent() throws {
    #expect(try queryItems(RealtimeOptionsRequest(symbol: "IBM", requireGreeks: false).url)["require_greeks"] == "false")
  }

  @Test(arguments: ["", "   "])
  func emptyContractIsRejected(contract: String) {
    #expect(throws: AlphaVantageError.self) { try RealtimeOptionsRequest(symbol: "IBM", contract: contract) }
  }

  // MARK: - Decoding

  @Test func decodesSingleContractWithGreeks() throws {
    let contracts = try decode("RealtimeOptionsContract")
    let call = try #require(contracts.first)
    #expect(contracts.count == 1)
    #expect(call.contractID == "IBM270115C00390000")
    #expect(call.symbol == "IBM")
    #expect(call.expiration == MarketDay(year: 2027, month: 1, day: 15))
    #expect(call.strike == Decimal(string: "390"))
    #expect(call.type == .call)
    #expect(call.last == Decimal(string: "6.3"))
    #expect(call.mark == Decimal(string: "6.88"))
    #expect(call.bid == Decimal(string: "6.6"))
    #expect(call.bidSize == 53)
    #expect(call.ask == Decimal(string: "7.15"))
    #expect(call.askSize == 11)
    #expect(call.volume == 63)
    #expect(call.openInterest == 1013)
    #expect(call.date == MarketDay("2025-02-28"))
    #expect(call.impliedVolatility == 0.23766)
    #expect(call.delta == 0.17818)
    #expect(call.gamma == 0.00317)
    #expect(call.theta == -0.02015)
    #expect(call.vega == 0.90231)
    #expect(call.rho == 0.71615)
  }

  @Test func decodesChainWithoutGreeks() throws {
    let chain = try decode("RealtimeOptionsChain")
    #expect(chain.map(\.type) == [.call, .put, .call, .put])
    #expect(chain.map(\.strike) == [20, 20, 30, 30].map { Decimal($0) })
    #expect(chain.allSatisfy { $0.impliedVolatility == nil && $0.delta == nil && $0.rho == nil })
    // Sorted by expiration, then strike, as documented.
    let keys = chain.map { ($0.expiration, $0.strike) }
    #expect(zip(keys, keys.dropFirst()).allSatisfy { $0 <= $1 })
  }

  @Test func artificialDemoDatesAreRejected() {
    // The demo chain's "2099-99-99" isn't a date; strict decoding refuses it rather than inventing one.
    #expect(throws: DecodingError.self) { try decode("RealtimeOptionsSampleChain") }
  }

  @Test func typesFollowTheCurrencyRule() throws {
    let call = try #require(decode("RealtimeOptionsContract").first)
    let _: [Decimal] = [call.strike, call.last, call.mark, call.bid, call.ask]
    let _: [Int64] = [call.bidSize, call.askSize, call.volume, call.openInterest]
    let _: [Double?] = [call.impliedVolatility, call.delta, call.gamma, call.theta, call.vega, call.rho]
  }

  private static let fields: [String: String] = [
    "contractID": "IBM270115C00390000", "symbol": "IBM", "expiration": "2027-01-15", "strike": "390.00",
    "type": "call", "last": "6.30", "mark": "6.88", "bid": "6.60", "bid_size": "53", "ask": "7.15", "ask_size": "11",
    "volume": "63", "open_interest": "1013", "date": "2025-02-28",
  ]

  @Test(arguments: [("type", "CALL"), ("type", "straddle"), ("strike", "390,00"), ("bid_size", "5.5"),
                    ("expiration", "2027-02-30"), ("date", "02/28/2025"), ("delta", "n/a"), ("implied_volatility", "23%")])
  func malformedValuesFailDecoding(field: String, value: String) throws {
    var fields = Self.fields
    fields[field] = value
    let data = try JSONEncoder().encode(fields)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(OptionContract.self, from: data) }
  }

  @Test func emptyGreeksDecodeAsNil() throws {
    var fields = Self.fields
    for key in ["implied_volatility", "delta", "gamma", "theta", "vega", "rho"] { fields[key] = "" }
    let contract = try JSONDecoder().decode(OptionContract.self, from: JSONEncoder().encode(fields))
    #expect(contract.impliedVolatility == nil && contract.vega == nil)
  }

  @Test func encodesDatesAsStrings() throws {
    let contract = try JSONDecoder().decode(OptionContract.self, from: JSONEncoder().encode(Self.fields))
    let json = try #require(String(data: JSONEncoder().encode(contract), encoding: .utf8))
    #expect(json.contains(#""expiration":"2027-01-15""#))
    #expect(json.contains(#""type":"call""#))
  }

  // MARK: - Client

  @Test func clientSendsParametersAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "RealtimeOptionsContract", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let contracts = try await api.realtimeOptions(symbol: "IBM", requireGreeks: true, contract: "IBM270115C00390000")
    #expect(contracts.first?.delta == 0.17818)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["function"] == "REALTIME_OPTIONS")
    #expect(items["require_greeks"] == "true")
    #expect(items["contract"] == "IBM270115C00390000")
    #expect(items["apikey"] == "demo")
  }
}

struct MarketDayTests {
  @Test(arguments: ["2027-01-15", "2024-02-29", "1000-01-01", "9999-12-31"])
  func roundTrips(string: String) throws {
    #expect(try #require(MarketDay(string)).rawValue == string)
  }

  @Test(arguments: ["2099-99-99", "2023-02-29", "2027-04-31", "2027-1-15", "27-01-15", "2027/01/15", "2027-01-15 ",
                    "2027-01-15T00:00", "２０２７-01-15", "", "0999-01-01"])
  func rejectsInvalid(string: String) {
    #expect(MarketDay(string) == nil)
  }

  @Test func components() throws {
    let day = try #require(MarketDay(year: 2027, month: 1, day: 5))
    #expect(day.rawValue == "2027-01-05")
    #expect((day.year, day.month, day.day) == (2027, 1, 5))
    #expect(MarketDay(year: 2027, month: 2, day: 29) == nil)
  }

  @Test func ordersChronologically() throws {
    #expect(try #require(MarketDay("2026-12-31")) < #require(MarketDay("2027-01-01")))
  }
}
