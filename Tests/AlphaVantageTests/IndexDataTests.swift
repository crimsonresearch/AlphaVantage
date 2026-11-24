//
//  IndexDataTests.swift
//
//  INDEX_DATA request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=INDEX_DATA&symbol=DJI&interval=weekly&apikey=demo (2026-11-23),
//  trimmed to the 60 most recent weeks plus the oldest (1997-04-04).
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

	private func decodeFixture() throws -> IndexTimeSeries {
		let data = try Bundle.module.mockData(forResource: "IndexDataDJIWeekly", withExtension: "json", subdirectory: "TestData")
		return try IndexDataRequest(symbol: .dji, interval: .weekly).responseDataTransformer(data)
	}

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

	@Test func mostRecentFirst() throws {
		let dates = try decodeFixture().data.map(\.date)
		#expect(dates == dates.sorted(by: >))
	}

	@Test func completedWeeksEndOnLastTradingDay() throws {
		// Friday, or Thursday when Friday is a market holiday (e.g. Good Friday). The first bar is the
		// current, incomplete week.
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = .gmt
		let parser = DateFormatter()
		parser.locale = Locale(identifier: "en_US_POSIX")
		parser.timeZone = .gmt
		parser.dateFormat = "yyyy-MM-dd"
		for bar in try decodeFixture().data.dropFirst() {
			let weekday = calendar.component(.weekday, from: try #require(parser.date(from: bar.date)))
			#expect([5, 6].contains(weekday), "\(bar.date) is not a Thursday or Friday")
		}
	}

	@Test func barsAreConsistent() throws {
		for bar in try decodeFixture().data {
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
