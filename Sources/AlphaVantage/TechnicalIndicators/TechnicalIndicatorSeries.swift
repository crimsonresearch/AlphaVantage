//
//  TechnicalIndicatorSeries.swift
//

import Foundation

/// Values of a technical indicator over time, from any of the technical indicator functions.
public struct TechnicalIndicatorSeries: Codable, Hashable, Sendable {
	/// The symbol the indicator was calculated for, for example `IBM`.
	public let symbol: String
	/// The indicator's name as Alpha Vantage gives it, for example `Simple Moving Average (SMA)`.
	public let indicatorName: String
	/// The latest data point's timestamp, `YYYY-MM-DD` or, for intraday intervals, `YYYY-MM-DD HH:MM:SS`.
	public let lastRefreshed: String
	/// Time between data points.
	public let interval: IndicatorInterval
	/// The time zone the timestamps are in, usually `US/Eastern`.
	public let timeZone: TimeZone
	/// The parameters Alpha Vantage used, by name, as it reports them: for example `Time Period` → `10`,
	/// `Series Type` → `open`, `Fast Limit` → `0.02`. Includes defaults for parameters that weren't sent.
	public let parameters: [String: String]
	/// The data points, latest first.
	public let values: [TechnicalIndicatorValue]

	/// Creates a series.
	///
	/// - Parameters:
	///   - symbol: The symbol.
	///   - indicatorName: The indicator's name.
	///   - lastRefreshed: The latest data point's timestamp.
	///   - interval: Time between data points.
	///   - timeZone: The time zone of the timestamps.
	///   - parameters: The parameters Alpha Vantage used.
	///   - values: The data points, latest first.
	public init(symbol: String, indicatorName: String, lastRefreshed: String, interval: IndicatorInterval, timeZone: TimeZone,
	            parameters: [String: String], values: [TechnicalIndicatorValue])
	{
		self.symbol = symbol
		self.indicatorName = indicatorName
		self.lastRefreshed = lastRefreshed
		self.interval = interval
		self.timeZone = timeZone
		self.parameters = parameters
		self.values = values
	}

	/// The instant a data point's timestamp names, in ``timeZone``. A date without a time is midnight at its start.
	///
	/// - Parameter value: One of ``values``.
	/// - Returns: The instant, or `nil` if the timestamp doesn't parse (it always does for decoded values).
	public func date(of value: TechnicalIndicatorValue) -> Date? {
		MarketDate.date(from: value.timestamp, in: timeZone)
	}
}

/// One data point of a ``TechnicalIndicatorSeries``.
public struct TechnicalIndicatorValue: Codable, Hashable, Sendable {
	/// `YYYY-MM-DD`, or `YYYY-MM-DD HH:MM` for intraday intervals, in the series' time zone.
	public let timestamp: String
	/// The values by field name, for example `["SMA": 254.032]` or `["MACD": …, "MACD_Signal": …, "MACD_Hist": …]`.
	/// ``TechnicalIndicator/fieldNames`` lists an indicator's fields.
	public let fields: [String: Decimal]

	/// Creates a data point.
	///
	/// - Parameters:
	///   - timestamp: The timestamp.
	///   - fields: The values by field name.
	public init(timestamp: String, fields: [String: Decimal]) {
		self.timestamp = timestamp
		self.fields = fields
	}

	/// The value of the field named `field`, or `nil` if there is no such field.
	public subscript(field: String) -> Decimal? {
		fields[field]
	}

	/// The value, for an indicator with exactly one field (most of them); `nil` for indicators with several.
	public var value: Decimal? {
		fields.count == 1 ? fields.values.first : nil
	}
}

// MARK: - Decoding Alpha Vantage's shape

extension TechnicalIndicatorSeries {
	/// Decodes Alpha Vantage's response: `Meta Data` with numbered keys (`1: Symbol`, `5.1: Fast Period`) and one
	/// `Technical Analysis: <name>` object keyed by timestamp.
	///
	/// - Parameters:
	///   - data: The response body.
	///   - fieldNames: The fields every data point must have, exactly.
	/// - Throws: `DecodingError` if the metadata lacks the symbol, indicator, last refreshed, interval or time zone, a
	///   key isn't numbered, the interval or time zone is unknown, there isn't exactly one `Technical Analysis` object,
	///   or a timestamp, field set or value is malformed.
	static func decode(from data: Data, fieldNames: [String]) throws -> TechnicalIndicatorSeries {
		let raw = try JSONDecoder().decode(RawResponse.self, from: data)
		var metadata: [String: String] = [:]
		for (key, value) in raw.metadata {
			guard let match = key.wholeMatch(of: /\d+(?:\.\d+)?: (.+)/) else {
				throw corrupted("Meta Data key is not numbered: \(key)")
			}
			metadata[String(match.1)] = value.string
		}
		func take(_ label: String) throws -> String {
			guard let value = metadata.removeValue(forKey: label), !value.isEmpty else {
				throw corrupted("Meta Data has no \(label)")
			}
			return value
		}
		let symbol = try take("Symbol")
		let indicatorName = try take("Indicator")
		let lastRefreshed = try take("Last Refreshed")
		guard isTimestamp(lastRefreshed) else {
			throw corrupted("Last Refreshed is not a timestamp: \(lastRefreshed)")
		}
		let intervalName = try take("Interval")
		guard let interval = IndicatorInterval(rawValue: intervalName) else {
			throw corrupted("Unknown interval \(intervalName)")
		}
		// Most indicators write the zone as "US/Eastern Time", which is not a zone identifier.
		let zoneName = try take("Time Zone")
		let identifier = zoneName.hasSuffix(" Time") ? String(zoneName.dropLast(5)) : zoneName
		guard let timeZone = TimeZone(identifier: identifier) else {
			throw corrupted("Unknown time zone \(zoneName)")
		}

		let expected = Set(fieldNames)
		var values: [TechnicalIndicatorValue] = []
		values.reserveCapacity(raw.series.count)
		for (timestamp, strings) in raw.series {
			guard isTimestamp(timestamp) else {
				throw corrupted("Not a timestamp: \(timestamp)")
			}
			guard Set(strings.keys) == expected else {
				throw corrupted("\(timestamp) has fields \(strings.keys.sorted()), expected \(fieldNames.sorted())")
			}
			var fields: [String: Decimal] = [:]
			for (name, string) in strings {
				guard let number = NumberString.decimal(string) else {
					throw corrupted("\(timestamp) \(name) is not a number: \(string)")
				}
				fields[name] = number
			}
			values.append(TechnicalIndicatorValue(timestamp: timestamp, fields: fields))
		}
		// JSON objects have no order; the timestamps sort chronologically as strings.
		values.sort { $0.timestamp > $1.timestamp }
		return TechnicalIndicatorSeries(symbol: symbol, indicatorName: indicatorName, lastRefreshed: lastRefreshed, interval: interval,
		                                timeZone: timeZone, parameters: metadata, values: values)
	}

	/// Whether `string` is `YYYY-MM-DD`, `YYYY-MM-DD HH:MM` or `YYYY-MM-DD HH:MM:SS` with a real date and time.
	static func isTimestamp(_ string: String) -> Bool {
		let parts = string.split(separator: " ", omittingEmptySubsequences: false)
		guard (1 ... 2).contains(parts.count), MarketDay(String(parts[0])) != nil else {
			return false
		}
		guard parts.count == 2 else {
			return true
		}
		let time = parts[1].split(separator: ":", omittingEmptySubsequences: false)
		guard (2 ... 3).contains(time.count), time.allSatisfy({ $0.utf8.count == 2 && $0.allSatisfy(\.isASCII) && $0.allSatisfy(\.isNumber) }) else {
			return false
		}
		let numbers = time.compactMap { Int($0) }
		return numbers.count == time.count && numbers[0] < 24 && numbers.dropFirst().allSatisfy { $0 < 60 }
	}

	private static func corrupted(_ message: String) -> DecodingError {
		.dataCorrupted(.init(codingPath: [], debugDescription: message))
	}

	/// The response as sent, before validation.
	private struct RawResponse: Decodable {
		let metadata: [String: MetadataValue]
		let series: [String: [String: String]]

		init(from decoder: any Decoder) throws {
			let container = try decoder.container(keyedBy: AnyKey.self)
			self.metadata = try container.decode([String: MetadataValue].self, forKey: AnyKey("Meta Data"))
			let analysisKeys = container.allKeys.filter { $0.stringValue.hasPrefix("Technical Analysis: ") }
			guard analysisKeys.count == 1, let key = analysisKeys.first else {
				throw TechnicalIndicatorSeries.corrupted("Expected one Technical Analysis object, found \(analysisKeys.count)")
			}
			self.series = try container.decode([String: [String: String]].self, forKey: key)
		}
	}

	/// A metadata value: a string, or a number for numeric parameters such as `5: Time Period`.
	private struct MetadataValue: Decodable {
		let string: String

		init(from decoder: any Decoder) throws {
			let container = try decoder.singleValueContainer()
			if let string = try? container.decode(String.self) {
				self.string = string
			} else if let integer = try? container.decode(Int.self) {
				self.string = String(integer)
			} else {
				self.string = try String(container.decode(Double.self))
			}
		}
	}

	private struct AnyKey: CodingKey {
		let stringValue: String
		var intValue: Int? { nil }

		init(_ string: String) {
			self.stringValue = string
		}

		init?(stringValue: String) {
			self.stringValue = stringValue
		}

		init?(intValue: Int) {
			nil
		}
	}
}
