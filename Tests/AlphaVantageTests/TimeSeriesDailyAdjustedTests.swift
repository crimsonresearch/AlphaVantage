//
//  TimeSeriesDailyAdjustedTests.swift
//
//  TIME_SERIES_DAILY_ADJUSTED request, decoding and client.
//  Fixture: https://www.alphavantage.co/query?function=TIME_SERIES_DAILY_ADJUSTED&symbol=IBM&apikey=demo
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct TimeSeriesDailyAdjustedTests {
	private func queryItems(_ url: URL?) -> [String: String] {
		guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
		return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
	}

	private func decodeFixture() throws -> TimeSeriesDailyAdjusted {
		let data = try Bundle.module.mockData(forResource: "TimeSeriesDailyAdjusted", withExtension: "json", subdirectory: "TestData")
		return try TimeSeriesDailyAdjustedRequest(symbol: "IBM").responseDataTransformer(data)
	}

	@Test func optionalParametersAreOmittedByDefault() throws {
		let items = try queryItems(TimeSeriesDailyAdjustedRequest(symbol: "IBM").url)
		#expect(items == ["function": "TIME_SERIES_DAILY_ADJUSTED", "symbol": "IBM"])
	}

	@Test func allParameters() throws {
		let request = TimeSeriesDailyAdjustedRequest(symbol: "TSCO.LON", outputSize: .full, entitlement: .realtime)
		#expect(try queryItems(request.url) == [
			"function": "TIME_SERIES_DAILY_ADJUSTED", "symbol": "TSCO.LON", "outputsize": "full", "entitlement": "realtime",
		])
	}

	@Test func decodesMetadata() throws {
		let metadata = try decodeFixture().metadata
		#expect(metadata.symbol == "IBM")
		#expect(metadata.information == "Daily Time Series with Splits and Dividend Events")
		#expect(metadata.outputSize == "Compact")
		#expect(metadata.timeZone == TimeZone(identifier: "US/Eastern"))
		// Last refreshed is 2026-11-20; checks the month is parsed as a month, not minutes.
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = .current
		let parts = calendar.dateComponents([.year, .month, .day], from: metadata.lastRefreshed)
		#expect(parts.year == 2026 && parts.month == 11 && parts.day == 20)
	}

	@Test func decodesBars() throws {
		let series = try decodeFixture()
		#expect(series.timeSeries.count == 100)
		let bar = try #require(series.timeSeries["2026-11-20"])
		#expect(bar.open == Decimal(string: "224.595"))
		#expect(bar.high == Decimal(string: "233.0"))
		#expect(bar.low == Decimal(string: "223.39"))
		#expect(bar.close == Decimal(string: "224.44"))
		#expect(bar.adjustedClose == Decimal(string: "224.44"))
		#expect(bar.volume == 7835748)
		#expect(bar.dividendAmount == 0)
		#expect(bar.splitCoefficient == 1)
	}

	@Test func decodesDividendAndAdjustedClose() throws {
		let bar = try #require(decodeFixture().timeSeries["2026-08-10"])
		#expect(bar.dividendAmount == Decimal(string: "1.69"))
		#expect(bar.close == Decimal(string: "236.31"))
		#expect(bar.adjustedClose == Decimal(string: "234.68802006335798"))
	}

	@Test(arguments: ["1. open", "6. volume", "8. split coefficient"])
	func invalidNumberFailsDecoding(field: String) throws {
		var bar: [String: String] = [
			"1. open": "1", "2. high": "1", "3. low": "1", "4. close": "1", "5. adjusted close": "1",
			"6. volume": "1", "7. dividend amount": "0", "8. split coefficient": "1",
		]
		bar[field] = "n/a"
		let data = try JSONEncoder().encode(bar)
		#expect(throws: DecodingError.self) {
			try JSONDecoder().decode(DailyAdjustedQuote.self, from: data)
		}
	}

	@Test func clientForwardsParameters() async throws {
		let captured = Mutex<URL?>(nil)
		let testIdentifier = UUID().uuidString
		try await MockURLProtocol.respond(withFixture: "TimeSeriesDailyAdjusted", forIdentifier: testIdentifier) { request in
			captured.withLock { $0 = request.url }
		}
		let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
		let series = try await api.timeSeriesDailyAdjusted(symbol: "IBM", outputSize: .full, entitlement: .delayed)
		#expect(series.metadata.symbol == "IBM")
		let items = queryItems(captured.withLock { $0 })
		#expect(items["function"] == "TIME_SERIES_DAILY_ADJUSTED")
		#expect(items["outputsize"] == "full")
		#expect(items["entitlement"] == "delayed")
		#expect(items["apikey"] == "demo")
	}
}
