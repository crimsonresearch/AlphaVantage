//
//  EarningsCallTranscriptTests.swift
//
//  EARNINGS_CALL_TRANSCRIPT request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=EARNINGS_CALL_TRANSCRIPT&symbol=IBM&quarter=2024Q1&apikey=demo
//  (fetched 2026-11-23), full response: 37 turns, 12 speakers.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct EarningsCallTranscriptTests {
  private func decodeFixture() throws -> EarningsCallTranscript {
    let data = try Bundle.module.mockData(forResource: "EarningsCallTranscriptIBM2024Q1", withExtension: "json", subdirectory: "TestData")
    return try EarningsCallTranscriptRequest(symbol: "IBM", quarter: #require(FiscalQuarter("2024Q1"))).responseDataTransformer(data)
  }

  // MARK: - Request

  @Test func requestURL() throws {
    let url = try EarningsCallTranscriptRequest(symbol: "IBM", quarter: #require(FiscalQuarter(year: 2024, quarter: 1))).url
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "EARNINGS_CALL_TRANSCRIPT"),
                      URLQueryItem(name: "symbol", value: "IBM"), URLQueryItem(name: "quarter", value: "2024Q1")])
  }

  @Test func quarterBoundary() throws {
    _ = try EarningsCallTranscriptRequest(symbol: "IBM", quarter: #require(FiscalQuarter("2010Q1")))
    let early = try #require(FiscalQuarter("2009Q4"))
    #expect(throws: AlphaVantageError.self) { try EarningsCallTranscriptRequest(symbol: "IBM", quarter: early) }
  }

  // MARK: - Decoding

  @Test func decodesHeader() throws {
    let transcript = try decodeFixture()
    #expect(transcript.symbol == "IBM")
    #expect(transcript.quarter == FiscalQuarter(year: 2024, quarter: 1))
    #expect(transcript.turns.count == 37)
  }

  @Test func decodesTurns() throws {
    let turns = try decodeFixture().turns
    let first = try #require(turns.first)
    #expect(first.speaker == "Olympia McNerney")
    #expect(first.title == "Global Head of Investor Relations")
    #expect(first.content.hasPrefix("Thank you. I'd like to welcome you to IBM's First Quarter 2024 Earnings Presentation."))
    #expect(first.sentiment == 0.6)
    #expect(Set(turns.map(\.speaker)).count == 12)
    #expect(turns.filter { $0.title == "CEO" }.allSatisfy { $0.speaker == "Arvind Krishna" })
    #expect(turns.filter { $0.title == "CFO" }.allSatisfy { $0.speaker == "James Kavanaugh" })
    #expect(turns.allSatisfy { !$0.content.isEmpty })
  }

  @Test func sentimentIsDouble() throws {
    let turns = try decodeFixture().turns
    let _: [Double] = turns.map(\.sentiment)
    #expect(turns.map(\.sentiment).min() == 0)
    #expect(turns.map(\.sentiment).max() == 0.8)
  }

  @Test(arguments: [#"{"symbol": "IBM", "quarter": "2024Q5", "transcript": []}"#,
                    #"{"symbol": "IBM", "quarter": "2024-Q1", "transcript": []}"#,
                    #"{"symbol": "IBM", "quarter": "2024Q1", "transcript": [{"speaker": "A", "title": "CEO", "content": "Hi", "sentiment": "high"}]}"#,
                    #"{"symbol": "IBM", "quarter": "2024Q1"}"#])
  func malformedResponsesFailDecoding(json: String) throws {
    let request = try EarningsCallTranscriptRequest(symbol: "IBM", quarter: #require(FiscalQuarter("2024Q1")))
    #expect(throws: DecodingError.self) { try request.responseDataTransformer(Data(json.utf8)) }
  }

  @Test func roundTrips() throws {
    let transcript = try decodeFixture()
    #expect(try JSONDecoder().decode(EarningsCallTranscript.self, from: JSONEncoder().encode(transcript)) == transcript)
  }

  // MARK: - Client

  @Test func clientFetchesTranscript() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "EarningsCallTranscriptIBM2024Q1", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let transcript = try await api.earningsCallTranscript(symbol: "IBM", quarter: #require(FiscalQuarter("2024Q1")))
    #expect(transcript.turns.count == 37)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "quarter", value: "2024Q1")))
    #expect(items.contains(URLQueryItem(name: "apikey", value: "demo")))
  }
}

struct FiscalQuarterTests {
  @Test(arguments: ["2024Q1", "2010Q4", "1999Q2"])
  func roundTrips(string: String) throws {
    #expect(try #require(FiscalQuarter(string)).rawValue == string)
  }

  @Test(arguments: ["2024Q0", "2024Q5", "2024q1", "24Q1", "2024Q12", "2024-Q1", "Q12024", "", "２０２４Q1"])
  func rejectsInvalid(string: String) {
    #expect(FiscalQuarter(string) == nil)
  }

  @Test func ordersChronologically() throws {
    #expect(try #require(FiscalQuarter("2023Q4")) < #require(FiscalQuarter("2024Q1")))
    #expect(try #require(FiscalQuarter("2024Q1")) < #require(FiscalQuarter("2024Q2")))
  }
}
