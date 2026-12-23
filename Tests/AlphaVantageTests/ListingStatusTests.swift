//
//  ListingStatusTests.swift
//
//  LISTING_STATUS request, CSV decoding and client.
//  Fixtures:
//  - ListingStatusActive: https://www.alphavantage.co/query?function=LISTING_STATUS&apikey=demo (fetched 2026-12-22),
//    trimmed to the header, the first 20 rows and six rows with quoted or empty names.
//  - ListingStatusDelisted20140710: https://www.alphavantage.co/query?function=LISTING_STATUS&date=2014-07-10&state=delisted&apikey=demo
//    (fetched 2026-12-22), as sent.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct ListingStatusTests {
  private func decode(_ fixture: String) throws -> [ListedSecurity] {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "csv", subdirectory: "TestData")
    return try ListingStatusRequest().responseDataTransformer(data)
  }

  private func decode(rows: String) throws -> [ListedSecurity] {
    let csv = "symbol,name,exchange,assetType,ipoDate,delistingDate,status\r\n" + rows
    return try ListingStatusRequest().responseDataTransformer(Data(csv.utf8))
  }

  @Test func requestURL() throws {
    let items = try URLComponents(url: ListingStatusRequest().url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items == [URLQueryItem(name: "function", value: "LISTING_STATUS")])
    let dated = try URLComponents(url: ListingStatusRequest(date: MarketDay("2014-07-10"), state: .delisted).url,
                                  resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(dated == [URLQueryItem(name: "function", value: "LISTING_STATUS"), URLQueryItem(name: "date", value: "2014-07-10"),
                      URLQueryItem(name: "state", value: "delisted")])
  }

  @Test func acceptsEarliestDate() throws {
    _ = try ListingStatusRequest(date: ListingStatusRequest.earliestDate)
  }

  @Test(arguments: ["2010-01-01", "1999-12-31"])
  func rejectsDatesBefore2010(day: String) {
    #expect(throws: AlphaVantageError.self) { try ListingStatusRequest(date: MarketDay(day)) }
  }

  @Test func decodesActiveListings() throws {
    let securities = try decode("ListingStatusActive")
    #expect(securities.count == 26)
    #expect(securities.first == ListedSecurity(symbol: "-P-HIZ", name: "Presurance Holdings Inc", exchange: "NASDAQ", assetType: .stock,
                                               ipoDate: MarketDay("2023-08-30"), delistingDate: nil, status: .active))
    #expect(securities.allSatisfy { $0.status == .active && $0.delistingDate == nil })
    let qqq = try #require(securities.first { $0.symbol == "QQQ" })
    #expect(qqq.name == "INVESCO QQQ TRUST, SERIES 1 ")
    #expect(qqq.assetType == .etf)
    #expect(securities.first { $0.symbol == "BXP" }?.name == "BXP, Inc.")
  }

  @Test func emptyNamesAreNil() throws {
    let securities = try decode("ListingStatusActive")
    #expect(securities.filter { $0.name == nil }.map(\.symbol) == ["ACFN", "NTEST-P", "ZZK"])
  }

  @Test func decodesDelistings() throws {
    let securities = try decode("ListingStatusDelisted20140710")
    #expect(securities.count == 434)
    #expect(securities.first == ListedSecurity(symbol: "AACC", name: "Asset Acceptance Capital Corp", exchange: "NASDAQ",
                                               assetType: .stock, ipoDate: MarketDay("2004-02-05"),
                                               delistingDate: MarketDay("2013-10-17"), status: .delisted))
    #expect(securities.allSatisfy { $0.status == .delisted && $0.delistingDate != nil })
  }

  @Test(arguments: ["X,x,NYSE,Bond,2020-01-01,null,Active", "X,x,NYSE,Stock,2020-01-01,null,Listed",
                    "X,x,NYSE,Stock,01/01/2020,null,Active", "X,x,NYSE,Stock,2020-01-01,None,Delisted",
                    ",x,NYSE,Stock,2020-01-01,null,Active", "X,x,,Stock,2020-01-01,null,Active"])
  func malformedRowsFail(row: String) {
    #expect(throws: DecodingError.self) { try decode(rows: row + "\r\n") }
  }

  @Test func missingColumnFails() {
    let csv = "symbol,name,exchange,assetType,ipoDate,status\r\nX,x,NYSE,Stock,2020-01-01,Active\r\n"
    #expect(throws: DecodingError.self) { try ListingStatusRequest().responseDataTransformer(Data(csv.utf8)) }
  }

  @Test func clientFetchesListingStatus() async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "ListingStatusDelisted20140710", extension: "csv", forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let securities = try await AlphaVantage.mocked(testIdentifier: identifier).listingStatus(date: MarketDay("2014-07-10"), state: .delisted)
    #expect(securities.count == 434)
    let items = try URLComponents(url: #require(captured.withLock { $0 }), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(items.contains(URLQueryItem(name: "function", value: "LISTING_STATUS")))
    #expect(items.contains(URLQueryItem(name: "date", value: "2014-07-10")))
    #expect(items.contains(URLQueryItem(name: "state", value: "delisted")))
  }

  @Test func clientRejectsEarlyDateWithoutSending() async {
    await #expect(throws: AlphaVantageError.self) {
      _ = try await AlphaVantage.mocked(testIdentifier: UUID().uuidString).listingStatus(date: MarketDay("2009-06-01"))
    }
  }
}
