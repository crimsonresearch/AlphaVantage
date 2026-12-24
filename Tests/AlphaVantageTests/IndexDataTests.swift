//
//  IndexDataTests.swift
//
//  INDEX_DATA request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=DJI&interval=weekly&apikey=demo (2026-11-23),
//  trimmed to the 60 most recent weeks plus the oldest (1997-04-04).
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=SPX&interval=weekly&apikey=demo (2026-11-23),
//  trimmed the same way (oldest 1997-03-07).
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=COMP&interval=weekly&apikey=demo (2026-11-23),
//  trimmed the same way (oldest 1997-04-04).
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=NDX&interval=weekly&apikey=demo (2026-11-23),
//  trimmed the same way (oldest 2017-01-06: NDX has only ~10 years of history, 517 weeks).
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=VIX&interval=weekly&apikey=demo (2026-11-23),
//  trimmed the same way (oldest 1990-01-05: VIX has the longest history, 1926 weeks).
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=RUT&interval=weekly&apikey=demo (2026-11-23),
//  trimmed the same way (oldest 2017-01-06, like NDX: 517 weeks).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct IndexDataTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decodeFixture(_ name: String = "IndexDataDJIWeekly") throws -> IndexTimeSeries {
    let data = try Bundle.module.mockData(forResource: name, withExtension: "json", subdirectory: "TestData")
    return try IndexDataRequest(symbol: .dji, interval: .weekly).responseDataTransformer(data)
  }

  private static let fixtures = ["IndexDataDJIWeekly", "IndexDataSPXWeekly", "IndexDataCOMPWeekly", "IndexDataNDXWeekly",
                                 "IndexDataVIXWeekly", "IndexDataRUTWeekly"]

  // MARK: - Request

  @Test(arguments: IndexInterval.allCases)
  func requestURL(interval: IndexInterval) throws {
    let items = try queryItems(IndexDataRequest(symbol: .dji, interval: interval).url)
    #expect(items == ["function": "INDEX_DATA", "symbol": "DJI", "interval": interval.rawValue])
  }

  @Test func knownIndexSymbols() {
    let symbols: [MarketIndex] = [.dji, .spx, .comp, .ndx, .vix, .rut]
    #expect(symbols.map(\.rawValue) == ["DJI", "SPX", "COMP", "NDX", "VIX", "RUT"])
  }

  @Test func otherIndicesFromCatalog() throws {
    let index: MarketIndex = "DJS"
    #expect(index == MarketIndex("DJS"))
    #expect(try queryItems(IndexDataRequest(symbol: index, interval: .monthly).url)["symbol"] == "DJS")
  }

  // MARK: - Decoding

  @Test func decodesHeader() throws {
    let series = try decodeFixture()
    #expect(series.symbol == .dji)
    #expect(series.name == "Dow Jones Industrial Average")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
  }

  @Test func decodesBars() throws {
    let data = try decodeFixture().data
    let current = try #require(data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "49239.91"))
    #expect(current.high == Decimal(string: "49810.26"))
    #expect(current.low == Decimal(string: "49033.31"))
    #expect(current.close == Decimal(string: "49595.31"))

    let lastWeek = data[1]
    #expect(lastWeek.date == "2026-11-20")
    #expect(lastWeek.high == Decimal(string: "52324.0"))
    #expect(lastWeek.close == Decimal(string: "48147.33"))

    let oldest = try #require(data.last)
    #expect(oldest.date == "1997-04-04")
    #expect(oldest.close == Decimal(string: "6526.07"))
  }

  @Test func decodesSPX() throws {
    let series = try decodeFixture("IndexDataSPXWeekly")
    #expect(series.symbol == .spx)
    #expect(series.name == "S&P 500 INDEX")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
    let current = try #require(series.data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "7227.41"))
    #expect(current.high == Decimal(string: "7295.6"))
    #expect(current.low == Decimal(string: "7152.66"))
    #expect(current.close == Decimal(string: "7237.17"))
    let oldest = try #require(series.data.last)
    #expect(oldest.date == "1997-03-07")
    #expect(oldest.close == Decimal(string: "804.97"))
  }

  @Test func decodesCOMP() throws {
    let series = try decodeFixture("IndexDataCOMPWeekly")
    #expect(series.symbol == .comp)
    #expect(series.name == "NASDAQ Composite Index")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
    let current = try #require(series.data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "24269.75"))
    #expect(current.high == Decimal(string: "24353.65"))
    #expect(current.low == Decimal(string: "23794.96"))
    #expect(current.close == Decimal(string: "24089.56"))
    let oldest = try #require(series.data.last)
    #expect(oldest.date == "1997-04-04")
    #expect(oldest.close == Decimal(string: "1236.73"))
  }

  @Test func decodesNDX() throws {
    let series = try decodeFixture("IndexDataNDXWeekly")
    #expect(series.symbol == .ndx)
    #expect(series.name == "NASDAQ-100 Index")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
    let current = try #require(series.data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "26889.29"))
    #expect(current.high == Decimal(string: "27018.88"))
    #expect(current.low == Decimal(string: "26386.42"))
    #expect(current.close == Decimal(string: "26746.1"))
    // Unlike DJI, SPX and COMP (1997), NDX history starts in 2017.
    let oldest = try #require(series.data.last)
    #expect(oldest.date == "2017-01-06")
    #expect(oldest.close == Decimal(string: "5007.08"))
  }

  @Test func decodesVIX() throws {
    let series = try decodeFixture("IndexDataVIXWeekly")
    #expect(series.symbol == .vix)
    #expect(series.name == "Cboe Volatility Index")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
    let current = try #require(series.data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "31.38"))
    #expect(current.high == Decimal(string: "35.08"))
    #expect(current.low == Decimal(string: "15.39"))
    #expect(current.close == Decimal(string: "26.62"))
    let oldest = try #require(series.data.last)
    #expect(oldest.date == "1990-01-05")
    #expect(oldest.close == Decimal(string: "20.11"))
  }

  @Test func decodesRUT() throws {
    let series = try decodeFixture("IndexDataRUTWeekly")
    #expect(series.symbol == .rut)
    #expect(series.name == "Russell 2000 Index")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 61)
    let current = try #require(series.data.first)
    #expect(current.date == "2026-11-23")
    #expect(current.open == Decimal(string: "2631.59"))
    #expect(current.high == Decimal(string: "2671.76"))
    #expect(current.low == Decimal(string: "2631.59"))
    #expect(current.close == Decimal(string: "2669.66"))
    let oldest = try #require(series.data.last)
    #expect(oldest.date == "2017-01-06")
    #expect(oldest.close == Decimal(string: "1367.28"))
  }

  @Test func everyDocumentedIndexHasAFixture() throws {
    let decoded = try Self.fixtures.map { try decodeFixture($0).symbol }
    #expect(Set(decoded) == [.dji, .spx, .comp, .ndx, .vix, .rut])
  }

  // MARK: - Other catalog indices

  // Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=DJS&interval=weekly&apikey=demo (2026-11-23):
  // the 60 most recent weeks, the two weeks either side of a 2019-2021 gap, and the oldest (2017-01-06).
  // Kept out of `fixtures`: DJS doesn't follow the major indices' patterns.

  @Test func decodesCatalogIndex() throws {
    let data = try Bundle.module.mockData(forResource: "IndexDataDJSWeekly", withExtension: "json", subdirectory: "TestData")
    let series = try IndexDataRequest(symbol: "DJS", interval: .weekly).responseDataTransformer(data)
    #expect(series.symbol == "DJS")
    #expect(series.name == "DJX SOQ")
    #expect(series.interval == .weekly)
    #expect(series.data.count == 63)
    // Six decimal places decode to the same Decimal.
    let latest = try #require(series.data.first)
    #expect(latest.open == Decimal(string: "523.29"))
    #expect(latest.close == Decimal(string: "491.13"))
    #expect(series.data.last?.date == "2017-01-06")
  }

  @Test func catalogIndexDiffersFromMajorIndices() throws {
    let data = try Bundle.module.mockData(forResource: "IndexDataDJSWeekly", withExtension: "json", subdirectory: "TestData")
    let dates = try IndexDataRequest(symbol: "DJS", interval: .weekly).responseDataTransformer(data).data.map(\.date)
    // No bar for the current, incomplete week: the latest is the previous Friday.
    #expect(dates.first == "2026-11-20")
    // A two-year gap with no data at all.
    let afterGap = try #require(dates.firstIndex(of: "2021-01-08"))
    #expect(dates[afterGap + 1] == "2019-01-30")
    // Some recent weeks end on a Wednesday (holiday weeks), not Thursday or Friday.
    #expect(dates.contains("2025-12-31"))
    #expect(dates.contains("2025-12-24"))
    #expect(dates == dates.sorted(by: >))
  }

  @Test func inconsistentSourceDataDecodesUnchanged() throws {
    // The full VIX history has bars Alpha Vantage got wrong, e.g. an open below the low. Decoding
    // checks format only, so these come through as-is rather than failing the whole series.
    let data = Data(#"{"date": "2004-11-12", "open": "2.58", "high": "14.48", "low": "12.64", "close": "13.33"}"#.utf8)
    let bar = try JSONDecoder().decode(IndexBar.self, from: data)
    #expect(bar.open == Decimal(string: "2.58"))
    #expect(bar.open < bar.low)
  }

  @Test func indicesCoverTheSameWeeks() throws {
    // All trimmed fixtures keep the 60 most recent weeks, fetched the same day.
    let dji = try decodeFixture().data.prefix(60).map(\.date)
    for fixture in Self.fixtures.dropFirst() {
      #expect(try decodeFixture(fixture).data.prefix(60).map(\.date) == dji, "\(fixture)")
    }
  }

  @Test(arguments: fixtures)
  func mostRecentFirst(fixture: String) throws {
    let dates = try decodeFixture(fixture).data.map(\.date)
    #expect(dates == dates.sorted(by: >))
  }

  @Test(arguments: fixtures)
  func completedWeeksEndOnLastTradingDay(fixture: String) throws {
    // Friday, or Thursday when Friday is a market holiday (e.g. Good Friday). The first bar is the
    // current, incomplete week. Not universal: the full VIX history has a week ending Monday
    // 2001-09-10, when markets closed after 9/11; the trimmed fixtures don't reach back that far.
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    let parser = DateFormatter()
    parser.locale = Locale(identifier: "en_US_POSIX")
    parser.timeZone = .gmt
    parser.dateFormat = "yyyy-MM-dd"
    for bar in try decodeFixture(fixture).data.dropFirst() {
      let weekday = try calendar.component(.weekday, from: #require(parser.date(from: bar.date)))
      #expect([5, 6].contains(weekday), "\(bar.date) is not a Thursday or Friday")
    }
  }

  @Test(arguments: fixtures)
  func barsAreConsistent(fixture: String) throws {
    for bar in try decodeFixture(fixture).data {
      #expect(bar.low <= bar.open && bar.open <= bar.high, "\(bar.date)")
      #expect(bar.low <= bar.close && bar.close <= bar.high, "\(bar.date)")
    }
  }

  @Test func levelsAreDecimal() throws {
    let bar = try #require(decodeFixture().data.first)
    let _: [Decimal] = [bar.open, bar.high, bar.low, bar.close]
  }

  private func barJSON(date: String = "2026-11-20", close: String = "1") -> Data {
    Data(#"{"date": "\#(date)", "open": "1", "high": "1", "low": "1", "close": "\#(close)"}"#.utf8)
  }

  @Test(arguments: ["2026-13-01", "20-11-2026", "2026-11-20 16:00:00", "", "yesterday"])
  func invalidDateFailsDecoding(date: String) {
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(IndexBar.self, from: barJSON(date: date)) }
  }

  @Test(arguments: ["12abc", "49,595.31", "n/a"])
  func invalidLevelFailsDecoding(close: String) {
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(IndexBar.self, from: barJSON(close: close)) }
  }

  @Test func unknownIntervalFailsDecoding() {
    let data = Data(#"{"symbol": "DJI", "name": "Dow", "interval": "hourly", "data": []}"#.utf8)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(IndexTimeSeries.self, from: data) }
  }

  // MARK: - Client

  @Test func clientFetchesSeries() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "IndexDataDJIWeekly", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let series = try await api.indexData(symbol: .dji, interval: .weekly)
    #expect(series.data.count == 61)
    let items = queryItems(captured.withLock { $0 })
    #expect(items == ["function": "INDEX_DATA", "symbol": "DJI", "interval": "weekly", "apikey": "demo"])
  }
}
