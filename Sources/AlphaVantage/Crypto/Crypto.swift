//
//  Crypto.swift
//

import Foundation
import HTTPRequestable

/// Which digital currency series to fetch, and its options.
public enum CryptoPeriod: Hashable, Sendable {
	/// `CRYPTO_INTRADAY` (premium). `outputSize` `.compact` is the latest 100 points.
	case intraday(IntradayInterval, outputSize: OutputSize? = nil)
	/// `DIGITAL_CURRENCY_DAILY`.
	case daily
	/// `DIGITAL_CURRENCY_WEEKLY`.
	case weekly
	/// `DIGITAL_CURRENCY_MONTHLY`.
	case monthly

	/// The Alpha Vantage function.
	public var function: Function {
		switch self {
		case .intraday: .cryptoIntraday
		case .daily: .digitalCurrencyDaily
		case .weekly: .digitalCurrencyWeekly
		case .monthly: .digitalCurrencyMonthly
		}
	}
}

/// Prices and volume of a digital currency in a market currency over time, from `CRYPTO_INTRADAY` or
/// `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`.
public struct CryptoTimeSeries: Codable, Hashable, Sendable {
	/// Alpha Vantage's description, for example `Daily Prices and Volumes for Digital Currency`.
	public let information: String
	/// Digital currency code, for example `BTC`.
	public let symbol: String
	/// Digital currency name, for example `Bitcoin`.
	public let name: String
	/// Market currency code, for example `EUR`.
	public let market: String
	/// Market currency name, for example `Euro`.
	public let marketName: String
	/// The latest bar's timestamp.
	public let lastRefreshed: String
	/// The intraday interval; `nil` for daily, weekly and monthly series.
	public let interval: IntradayInterval?
	/// The output size; sent for intraday series only.
	public let outputSize: OutputSize?
	/// The time zone of the timestamps, usually UTC.
	public let timeZone: TimeZone
	/// The bars, latest first.
	public let bars: [CryptoBar]

	/// Creates a series.
	///
	/// - Parameters:
	///   - information: Alpha Vantage's description.
	///   - symbol: Digital currency code.
	///   - name: Digital currency name.
	///   - market: Market currency code.
	///   - marketName: Market currency name.
	///   - lastRefreshed: The latest bar's timestamp.
	///   - interval: The intraday interval.
	///   - outputSize: The output size.
	///   - timeZone: The time zone of the timestamps.
	///   - bars: The bars, latest first.
	public init(information: String, symbol: String, name: String, market: String, marketName: String, lastRefreshed: String,
	            interval: IntradayInterval?, outputSize: OutputSize?, timeZone: TimeZone, bars: [CryptoBar])
	{
		self.information = information
		self.symbol = symbol
		self.name = name
		self.market = market
		self.marketName = marketName
		self.lastRefreshed = lastRefreshed
		self.interval = interval
		self.outputSize = outputSize
		self.timeZone = timeZone
		self.bars = bars
	}

	/// Reads Alpha Vantage's response. Intraday volumes arrive as JSON numbers, the others as strings; both decode.
	///
	/// - Throws: `DecodingError` for missing metadata, an unknown interval, output size or time zone, or a malformed
	///   timestamp, price or volume.
	static func decode(from data: Data) throws -> CryptoTimeSeries {
		var series = try NumberedTimeSeries(data: data, seriesPrefix: "Time Series ",
		                                    fields: ["open", "high", "low", "close", "volume"])
		let information = try series.take("Information")
		let symbol = try series.take("Digital Currency Code")
		let name = try series.take("Digital Currency Name")
		let market = try series.take("Market Code")
		let marketName = try series.take("Market Name")
		let lastRefreshed = try series.takeLastRefreshed()
		var interval: IntradayInterval?
		if let value = series.metadata.removeValue(forKey: "Interval") {
			guard let parsed = IntradayInterval(rawValue: value) else {
				throw NumberedTimeSeries.corrupted("Unknown interval \(value)")
			}
			interval = parsed
		}
		let outputSize = try series.takeOutputSize()
		let timeZone = try series.takeTimeZone()
		let bars = try series.rows.map { row in
			func number(_ field: String) throws -> Decimal {
				try NumberedTimeSeries.decimal(row.fields[field], field: field, timestamp: row.timestamp)
			}
			return try CryptoBar(timestamp: row.timestamp, open: number("open"), high: number("high"), low: number("low"),
			                     close: number("close"), volume: number("volume"))
		}
		return CryptoTimeSeries(information: information, symbol: symbol, name: name, market: market, marketName: marketName,
		                        lastRefreshed: lastRefreshed, interval: interval, outputSize: outputSize, timeZone: timeZone, bars: bars)
	}
}

/// One bar of a ``CryptoTimeSeries``. Prices are in the market currency.
public struct CryptoBar: Codable, Hashable, Sendable {
	/// `YYYY-MM-DD`, or `YYYY-MM-DD HH:MM:SS` for intraday series. The current, incomplete week or month is dated by
	/// today.
	public let timestamp: String
	/// Opening price.
	public let open: Decimal
	/// Highest price.
	public let high: Decimal
	/// Lowest price.
	public let low: Decimal
	/// Closing price.
	public let close: Decimal
	/// Volume traded, in units of the digital currency.
	public let volume: Decimal

	/// Creates a bar.
	///
	/// - Parameters:
	///   - timestamp: The bar's timestamp.
	///   - open: Opening price.
	///   - high: Highest price.
	///   - low: Lowest price.
	///   - close: Closing price.
	///   - volume: Volume traded.
	public init(timestamp: String, open: Decimal, high: Decimal, low: Decimal, close: Decimal, volume: Decimal) {
		self.timestamp = timestamp
		self.open = open
		self.high = high
		self.low = low
		self.close = close
		self.volume = volume
	}
}

/// `CRYPTO_INTRADAY` or `DIGITAL_CURRENCY_DAILY`, `_WEEKLY` or `_MONTHLY`: digital currency prices over time.
@Endpoint
public struct CryptoTimeSeriesRequest: HTTPRequestConfigurable {
	public typealias ResultType = CryptoTimeSeries

	/// Creates a digital currency series request. Options left `nil` are not sent.
	///
	/// - Parameters:
	///   - symbol: Digital currency code, for example `BTC`.
	///   - market: Market currency code, for example `EUR`.
	///   - period: Which series, with its options.
	public init(symbol: String, market: String, period: CryptoPeriod) {
		queryItems.append(URLQueryItem(name: "function", value: period.function.rawValue))
		queryItems.append(URLQueryItem(name: "symbol", value: symbol))
		queryItems.append(URLQueryItem(name: "market", value: market))
		if case .intraday(let interval, let outputSize) = period {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
			if let outputSize {
				queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
			}
		}
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in try CryptoTimeSeries.decode(from: data) }
	}
}
