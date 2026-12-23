//
//  Forex.swift
//

import Foundation
import HTTPRequestable

/// The realtime exchange rate between two currencies, physical or digital, from `CURRENCY_EXCHANGE_RATE`.
public struct CurrencyExchangeRate: Codable, Hashable, Sendable {
	/// Source currency code, for example `BTC` or `USD`.
	public let fromCode: String
	/// Source currency name, for example `Bitcoin`.
	public let fromName: String
	/// Destination currency code, for example `EUR`.
	public let toCode: String
	/// Destination currency name, for example `Euro`.
	public let toName: String
	/// Units of the destination currency per unit of the source currency.
	public let rate: Decimal
	/// When the rate was taken, `YYYY-MM-DD HH:MM:SS` in ``timeZone``.
	public let lastRefreshed: String
	/// The time zone of ``lastRefreshed``, usually UTC.
	public let timeZone: TimeZone
	/// Bid price. `nil` when Alpha Vantage has none.
	public let bidPrice: Decimal?
	/// Ask price. `nil` when Alpha Vantage has none.
	public let askPrice: Decimal?

	/// Creates an exchange rate.
	///
	/// - Parameters:
	///   - fromCode: Source currency code.
	///   - fromName: Source currency name.
	///   - toCode: Destination currency code.
	///   - toName: Destination currency name.
	///   - rate: Units of the destination currency per unit of the source currency.
	///   - lastRefreshed: When the rate was taken.
	///   - timeZone: The time zone of `lastRefreshed`.
	///   - bidPrice: Bid price.
	///   - askPrice: Ask price.
	public init(fromCode: String, fromName: String, toCode: String, toName: String, rate: Decimal, lastRefreshed: String,
	            timeZone: TimeZone, bidPrice: Decimal?, askPrice: Decimal?)
	{
		self.fromCode = fromCode
		self.fromName = fromName
		self.toCode = toCode
		self.toName = toName
		self.rate = rate
		self.lastRefreshed = lastRefreshed
		self.timeZone = timeZone
		self.bidPrice = bidPrice
		self.askPrice = askPrice
	}

	/// Reads Alpha Vantage's `Realtime Currency Exchange Rate` object.
	///
	/// - Throws: `DecodingError` if a field other than bid or ask is missing, a key isn't numbered, the time zone is
	///   unknown, or a number or timestamp is malformed.
	static func decode(from data: Data) throws -> CurrencyExchangeRate {
		let object = try JSONDecoder().decode([String: [String: String]].self, from: data)
		guard let raw = object["Realtime Currency Exchange Rate"] else {
			throw NumberedTimeSeries.corrupted("No Realtime Currency Exchange Rate object")
		}
		var fields: [String: String] = [:]
		for (key, value) in raw {
			guard let match = key.wholeMatch(of: /\d+\. (.+)/) else {
				throw NumberedTimeSeries.corrupted("Key is not numbered: \(key)")
			}
			fields[String(match.1)] = value
		}
		func required(_ label: String) throws -> String {
			guard let value = fields[label], !value.isEmpty else {
				throw NumberedTimeSeries.corrupted("No \(label)")
			}
			return value
		}
		func price(_ label: String) throws -> Decimal? {
			guard let value = fields[label], !["", "-", "None", "n/a"].contains(value) else {
				return nil
			}
			return try NumberedTimeSeries.decimal(value, field: label, timestamp: "exchange rate")
		}
		let lastRefreshed = try required("Last Refreshed")
		guard MarketDate.isTimestamp(lastRefreshed) else {
			throw NumberedTimeSeries.corrupted("Last Refreshed is not a timestamp: \(lastRefreshed)")
		}
		let zoneName = try required("Time Zone")
		guard let timeZone = TimeZone(identifier: zoneName) else {
			throw NumberedTimeSeries.corrupted("Unknown time zone \(zoneName)")
		}
		return try CurrencyExchangeRate(
			fromCode: required("From_Currency Code"), fromName: required("From_Currency Name"),
			toCode: required("To_Currency Code"), toName: required("To_Currency Name"),
			rate: NumberedTimeSeries.decimal(required("Exchange Rate"), field: "Exchange Rate", timestamp: lastRefreshed),
			lastRefreshed: lastRefreshed, timeZone: timeZone, bidPrice: price("Bid Price"), askPrice: price("Ask Price")
		)
	}
}

/// `CURRENCY_EXCHANGE_RATE`: the realtime exchange rate between two physical or digital currencies.
@Endpoint(queryItems: ["function": Function.currencyExchangeRate.rawValue])
public struct CurrencyExchangeRateRequest: HTTPRequestConfigurable {
	public typealias ResultType = CurrencyExchangeRate

	/// Creates an exchange rate request.
	///
	/// - Parameters:
	///   - from: Source currency code, for example `USD` or `BTC`.
	///   - to: Destination currency code, for example `JPY` or `EUR`.
	public init(from: String, to: String) {
		queryItems.append(URLQueryItem(name: "from_currency", value: from))
		queryItems.append(URLQueryItem(name: "to_currency", value: to))
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in try CurrencyExchangeRate.decode(from: data) }
	}
}

/// Which forex series to fetch, and its options.
public enum ForexPeriod: Hashable, Sendable {
	/// `FX_INTRADAY` (premium). `outputSize` `.compact` is the latest 100 points.
	case intraday(IntradayInterval, outputSize: OutputSize? = nil)
	/// `FX_DAILY`. `outputSize` `.compact` is the latest 100 points.
	case daily(outputSize: OutputSize? = nil)
	/// `FX_WEEKLY`.
	case weekly
	/// `FX_MONTHLY`.
	case monthly

	/// The Alpha Vantage function.
	public var function: Function {
		switch self {
		case .intraday: .fxIntraday
		case .daily: .fxDaily
		case .weekly: .fxWeekly
		case .monthly: .fxMonthly
		}
	}
}

/// Open, high, low and close exchange rates of a currency pair over time, from `FX_INTRADAY`, `FX_DAILY`, `FX_WEEKLY`
/// or `FX_MONTHLY`.
public struct ForexTimeSeries: Codable, Hashable, Sendable {
	/// Alpha Vantage's description, for example `Forex Daily Prices (open, high, low, close)`.
	public let information: String
	/// Source currency code, for example `EUR`.
	public let fromSymbol: String
	/// Destination currency code, for example `USD`.
	public let toSymbol: String
	/// The latest bar's timestamp.
	public let lastRefreshed: String
	/// The intraday interval; `nil` for daily, weekly and monthly series.
	public let interval: IntradayInterval?
	/// The output size; sent for intraday and daily series only.
	public let outputSize: OutputSize?
	/// The time zone of the timestamps, usually UTC.
	public let timeZone: TimeZone
	/// The bars, latest first.
	public let bars: [ForexBar]

	/// Creates a series.
	///
	/// - Parameters:
	///   - information: Alpha Vantage's description.
	///   - fromSymbol: Source currency code.
	///   - toSymbol: Destination currency code.
	///   - lastRefreshed: The latest bar's timestamp.
	///   - interval: The intraday interval.
	///   - outputSize: The output size.
	///   - timeZone: The time zone of the timestamps.
	///   - bars: The bars, latest first.
	public init(information: String, fromSymbol: String, toSymbol: String, lastRefreshed: String, interval: IntradayInterval?,
	            outputSize: OutputSize?, timeZone: TimeZone, bars: [ForexBar])
	{
		self.information = information
		self.fromSymbol = fromSymbol
		self.toSymbol = toSymbol
		self.lastRefreshed = lastRefreshed
		self.interval = interval
		self.outputSize = outputSize
		self.timeZone = timeZone
		self.bars = bars
	}

	/// Reads Alpha Vantage's response.
	///
	/// - Throws: `DecodingError` for missing metadata, an unknown interval, output size or time zone, or a malformed
	///   timestamp or rate.
	static func decode(from data: Data) throws -> ForexTimeSeries {
		var series = try NumberedTimeSeries(data: data, seriesPrefix: "Time Series FX (", fields: ["open", "high", "low", "close"])
		let information = try series.take("Information")
		let fromSymbol = try series.take("From Symbol")
		let toSymbol = try series.take("To Symbol")
		let lastRefreshed = try series.takeLastRefreshed()
		var interval: IntradayInterval?
		if let name = series.metadata.removeValue(forKey: "Interval") {
			guard let value = IntradayInterval(rawValue: name) else {
				throw NumberedTimeSeries.corrupted("Unknown interval \(name)")
			}
			interval = value
		}
		let outputSize = try series.takeOutputSize()
		let timeZone = try series.takeTimeZone()
		let bars = try series.rows.map { row in
			try ForexBar(timestamp: row.timestamp,
			             open: NumberedTimeSeries.decimal(row.fields["open"], field: "open", timestamp: row.timestamp),
			             high: NumberedTimeSeries.decimal(row.fields["high"], field: "high", timestamp: row.timestamp),
			             low: NumberedTimeSeries.decimal(row.fields["low"], field: "low", timestamp: row.timestamp),
			             close: NumberedTimeSeries.decimal(row.fields["close"], field: "close", timestamp: row.timestamp))
		}
		return ForexTimeSeries(information: information, fromSymbol: fromSymbol, toSymbol: toSymbol, lastRefreshed: lastRefreshed,
		                       interval: interval, outputSize: outputSize, timeZone: timeZone, bars: bars)
	}
}

/// One bar of a ``ForexTimeSeries``: units of the destination currency per unit of the source currency.
public struct ForexBar: Codable, Hashable, Sendable {
	/// `YYYY-MM-DD`, or `YYYY-MM-DD HH:MM:SS` for intraday series. Weekly and monthly bars are dated by their last
	/// trading day.
	public let timestamp: String
	/// Opening rate.
	public let open: Decimal
	/// Highest rate.
	public let high: Decimal
	/// Lowest rate.
	public let low: Decimal
	/// Closing rate.
	public let close: Decimal

	/// Creates a bar.
	///
	/// - Parameters:
	///   - timestamp: The bar's timestamp.
	///   - open: Opening rate.
	///   - high: Highest rate.
	///   - low: Lowest rate.
	///   - close: Closing rate.
	public init(timestamp: String, open: Decimal, high: Decimal, low: Decimal, close: Decimal) {
		self.timestamp = timestamp
		self.open = open
		self.high = high
		self.low = low
		self.close = close
	}
}

/// `FX_INTRADAY`, `FX_DAILY`, `FX_WEEKLY` or `FX_MONTHLY`: exchange rates of a currency pair over time.
@Endpoint
public struct ForexTimeSeriesRequest: HTTPRequestConfigurable {
	public typealias ResultType = ForexTimeSeries

	/// Creates a forex series request. Options left `nil` are not sent.
	///
	/// - Parameters:
	///   - from: Source currency code, for example `EUR`.
	///   - to: Destination currency code, for example `USD`.
	///   - period: Which series, with its options.
	public init(from: String, to: String, period: ForexPeriod) {
		queryItems.append(URLQueryItem(name: "function", value: period.function.rawValue))
		queryItems.append(URLQueryItem(name: "from_symbol", value: from))
		queryItems.append(URLQueryItem(name: "to_symbol", value: to))
		switch period {
		case .intraday(let interval, let outputSize):
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
			if let outputSize {
				queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
			}
		case .daily(let outputSize):
			if let outputSize {
				queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
			}
		case .weekly, .monthly:
			break
		}
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in try ForexTimeSeries.decode(from: data) }
	}
}
