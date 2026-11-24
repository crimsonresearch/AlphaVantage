//
//  IndexTimeSeries.swift
//

import Foundation

/// Open, high, low and close history for a market index, from `INDEX_DATA`.
public struct IndexTimeSeries: Codable, Hashable, Sendable {
	/// The index symbol, for example `DJI`.
	public let symbol: MarketIndex
	/// The index name, for example `Dow Jones Industrial Average`.
	public let name: String
	/// Time between data points.
	public let interval: IndexInterval
	/// Data points, most recent first.
	public let data: [IndexBar]

	/// Creates an index time series.
	///
	/// - Parameters:
	///   - symbol: The index symbol.
	///   - name: The index name.
	///   - interval: Time between data points.
	///   - data: Data points, most recent first.
	public init(symbol: MarketIndex, name: String, interval: IndexInterval, data: [IndexBar]) {
		self.symbol = symbol
		self.name = name
		self.interval = interval
		self.data = data
	}
}

/// One data point of an ``IndexTimeSeries``. Index levels are `Decimal`. Indices report no volume.
///
/// Values come through exactly as Alpha Vantage reports them. A few historical bars are inconsistent
/// (for example a VIX open below the low in 2004), so don't assume `low <= open <= high` for old data.
public struct IndexBar: Codable, Hashable, Sendable {
	/// The period's date, `YYYY-MM-DD`. For weekly and monthly data, the period's last trading day; the
	/// current, incomplete period, when present, is dated by its latest trading day so far. Some catalog
	/// indices (for example `DJS`) have no current-period bar and can have multi-year gaps.
	///
	/// Kept as a string because the response gives no time zone; parse it in the index's market zone if needed.
	public let date: String
	/// Opening level.
	public let open: Decimal
	/// Highest level.
	public let high: Decimal
	/// Lowest level.
	public let low: Decimal
	/// Closing level.
	public let close: Decimal

	/// Creates a data point.
	///
	/// - Parameters:
	///   - date: The period's date, `YYYY-MM-DD`.
	///   - open: Opening level.
	///   - high: Highest level.
	///   - low: Lowest level.
	///   - close: Closing level.
	public init(date: String, open: Decimal, high: Decimal, low: Decimal, close: Decimal) {
		self.date = date
		self.open = open
		self.high = high
		self.low = low
		self.close = close
	}

	/// Decodes a data point from Alpha Vantage's string-valued fields.
	///
	/// - Throws: `DecodingError.dataCorrupted` if `date` is not `YYYY-MM-DD` or a level is not a number.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let date = try container.decode(String.self, forKey: .date)
		// Validate only. A shared Sendable parse strategy: creating a DateFormatter per bar is slow.
		guard date.utf8.count == 10, (try? Date(date, strategy: Self.dateStrategy)) != nil else {
			throw DecodingError.dataCorruptedError(forKey: .date, in: container, debugDescription: "Not a YYYY-MM-DD date: \(date)")
		}
		self.date = date
		self.open = try container.decodeDecimalString(forKey: .open)
		self.high = try container.decodeDecimalString(forKey: .high)
		self.low = try container.decodeDecimalString(forKey: .low)
		self.close = try container.decodeDecimalString(forKey: .close)
	}

	/// `YYYY-MM-DD`, rejecting out-of-range months and days.
	private static let dateStrategy = Date.ISO8601FormatStyle(timeZone: .gmt).year().month().day()

	private enum CodingKeys: String, CodingKey {
		case date
		case open
		case high
		case low
		case close
	}
}
