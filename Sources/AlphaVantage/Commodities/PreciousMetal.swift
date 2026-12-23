//
//  PreciousMetal.swift
//

import Foundation
import HTTPRequestable

/// Gold or silver, for `GOLD_SILVER_SPOT` and `GOLD_SILVER_HISTORY`.
public enum PreciousMetal: String, Codable, Hashable, CaseIterable, Sendable {
	/// Gold (`XAU`).
	case gold = "GOLD"
	/// Silver (`XAG`).
	case silver = "SILVER"
}

/// The live spot price of gold or silver, from `GOLD_SILVER_SPOT`.
public struct PreciousMetalSpotPrice: Codable, Hashable, Sendable {
	/// The quoted pair, for example `XAGUSD`.
	public let nominal: String
	/// When the price was taken.
	///
	/// Alpha Vantage sends `YYYY-MM-DD HH:MM:SS` without a time zone; it is read as UTC, which matches what the API
	/// has been observed to send.
	public let timestamp: Date
	/// Price per troy ounce, in the pair's quote currency.
	public let price: Decimal

	/// Creates a spot price.
	///
	/// - Parameters:
	///   - nominal: The quoted pair.
	///   - timestamp: When the price was taken.
	///   - price: Price per troy ounce.
	public init(nominal: String, timestamp: Date, price: Decimal) {
		self.nominal = nominal
		self.timestamp = timestamp
		self.price = price
	}

	/// Decodes a spot price; the price arrives as a string.
	///
	/// - Throws: `DecodingError` if a field is missing, the timestamp isn't `YYYY-MM-DD HH:MM:SS`, or the price isn't
	///   a number.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.nominal = try container.decode(String.self, forKey: .nominal)
		let timestamp = try container.decode(String.self, forKey: .timestamp)
		guard let date = UTCTimestamp.date(from: timestamp) else {
			throw DecodingError.dataCorruptedError(forKey: .timestamp, in: container, debugDescription: "Not a timestamp: \(timestamp)")
		}
		self.timestamp = date
		self.price = try container.decodeDecimalString(forKey: .price)
	}

	/// Encodes in Alpha Vantage's shape: the timestamp as `YYYY-MM-DD HH:MM:SS` in UTC and the price as a string.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(nominal, forKey: .nominal)
		try container.encode(UTCTimestamp.string(from: timestamp), forKey: .timestamp)
		try container.encode(price.description, forKey: .price)
	}

	private enum CodingKeys: String, CodingKey {
		case nominal
		case timestamp
		case price
	}
}

/// Historical gold or silver prices, from `GOLD_SILVER_HISTORY`.
public struct PreciousMetalHistory: Codable, Hashable, Sendable {
	/// The quoted pair, for example `XAGUSD`.
	public let nominal: String
	/// The prices, in the order sent: latest first.
	public let prices: [PreciousMetalPrice]

	/// Creates a price history.
	///
	/// - Parameters:
	///   - nominal: The quoted pair.
	///   - prices: The prices.
	public init(nominal: String, prices: [PreciousMetalPrice]) {
		self.nominal = nominal
		self.prices = prices
	}

	private enum CodingKeys: String, CodingKey {
		case nominal
		case prices = "data"
	}
}

/// The price of gold or silver on one day.
public struct PreciousMetalPrice: Codable, Hashable, Sendable {
	/// The day, or the first day of the week or month.
	public let date: MarketDay
	/// Price per troy ounce, in the pair's quote currency.
	public let price: Decimal

	/// Creates a price.
	///
	/// - Parameters:
	///   - date: The day.
	///   - price: Price per troy ounce.
	public init(date: MarketDay, price: Decimal) {
		self.date = date
		self.price = price
	}

	/// Decodes a price; it arrives as a string.
	///
	/// - Throws: `DecodingError` if the date or price is missing or malformed.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.date = try container.decode(MarketDay.self, forKey: .date)
		self.price = try container.decodeDecimalString(forKey: .price)
	}

	/// Encodes in Alpha Vantage's shape: the price as a string.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(date, forKey: .date)
		try container.encode(price.description, forKey: .price)
	}

	private enum CodingKeys: String, CodingKey {
		case date
		case price
	}
}

/// `GOLD_SILVER_SPOT`: the live spot price of gold or silver.
@Endpoint(queryItems: ["function": Function.goldSilverSpot.rawValue])
public struct GoldSilverSpotRequest: HTTPRequestConfigurable {
	public typealias ResultType = PreciousMetalSpotPrice

	/// Creates a spot price request.
	///
	/// - Parameter metal: Gold or silver.
	public init(metal: PreciousMetal) {
		queryItems.append(URLQueryItem(name: "symbol", value: metal.rawValue))
	}
}

/// `GOLD_SILVER_HISTORY`: daily, weekly or monthly gold or silver prices.
@Endpoint(queryItems: ["function": Function.goldSilverHistory.rawValue])
public struct GoldSilverHistoryRequest: HTTPRequestConfigurable {
	public typealias ResultType = PreciousMetalHistory

	/// Creates a price history request.
	///
	/// - Parameters:
	///   - metal: Gold or silver.
	///   - interval: Time between prices.
	public init(metal: PreciousMetal, interval: DailySeriesInterval) {
		queryItems.append(URLQueryItem(name: "symbol", value: metal.rawValue))
		queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
	}
}

/// `YYYY-MM-DD HH:MM:SS` timestamps, read and written as UTC.
enum UTCTimestamp {
	private static let utc = TimeZone(identifier: "UTC") ?? .gmt

	/// Parses `YYYY-MM-DD HH:MM:SS` as UTC, or returns `nil` unless the string is exactly that and a real time.
	static func date(from string: String) -> Date? {
		let parts = string.split(separator: " ", omittingEmptySubsequences: false)
		guard parts.count == 2, let day = MarketDay(String(parts[0])) else {
			return nil
		}
		let time = Array(parts[1].utf8)
		guard time.count == 8, time[2] == UInt8(ascii: ":"), time[5] == UInt8(ascii: ":"),
		      time.enumerated().allSatisfy({ [2, 5].contains($0.offset) || (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0.element) })
		else {
			return nil
		}
		func number(_ range: Range<Int>) -> Int { Int(String(decoding: time[range], as: UTF8.self)) ?? -1 }
		let hour = number(0 ..< 2), minute = number(3 ..< 5), second = number(6 ..< 8)
		guard (0 ..< 24).contains(hour), (0 ..< 60).contains(minute), (0 ..< 60).contains(second) else {
			return nil
		}
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = utc
		return calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day,
		                                          hour: hour, minute: minute, second: second))
	}

	/// Formats `date` in UTC as `YYYY-MM-DD HH:MM:SS`.
	static func string(from date: Date) -> String {
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = utc
		let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
		func pad(_ value: Int?) -> String {
			let value = value ?? 0
			return value < 10 ? "0\(value)" : "\(value)"
		}
		return "\(parts.year ?? 0)-\(pad(parts.month))-\(pad(parts.day)) \(pad(parts.hour)):\(pad(parts.minute)):\(pad(parts.second))"
	}
}
