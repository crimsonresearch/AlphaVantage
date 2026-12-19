//
//  ETFProfile.swift
//

import Foundation

/// Key metrics, sector allocation and holdings of an ETF, from `ETF_PROFILE`.
///
/// A metric is `nil` when Alpha Vantage has no value for it: the field is missing, `null`, empty, `n/a`, `None` or `-`.
/// Ratios and weights are fractions (`0.0883` is 8.83%). The response doesn't include the ETF's symbol.
public struct ETFProfile: Codable, Hashable, Sendable {
	/// Share of the fund in one sector.
	public struct Sector: Codable, Hashable, Sendable {
		/// Sector name, in capitals as sent, for example `INFORMATION TECHNOLOGY`.
		public let name: String
		/// Weight in the fund, as a fraction.
		public let weight: Double

		/// Creates a sector allocation.
		///
		/// - Parameters:
		///   - name: Sector name.
		///   - weight: Weight in the fund, as a fraction.
		public init(name: String, weight: Double) {
			self.name = name
			self.weight = weight
		}

		/// Decodes a sector allocation.
		///
		/// - Throws: `DecodingError` if a field is missing or the weight is not a number.
		public init(from decoder: any Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.name = try container.decode(String.self, forKey: .name)
			self.weight = try container.decodeDoubleString(forKey: .weight)
		}

		/// Encodes in Alpha Vantage's shape, with the weight as a string.
		public func encode(to encoder: any Encoder) throws {
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(name, forKey: .name)
			try container.encode(plainString(weight), forKey: .weight)
		}

		private enum CodingKeys: String, CodingKey {
			case name = "sector"
			case weight
		}
	}

	/// One position in the fund.
	public struct Holding: Codable, Hashable, Sendable {
		/// Symbol of the holding. `nil` for positions without one, such as cash and futures.
		public let symbol: String?
		/// Name of the holding, for example `APPLE INC`.
		public let description: String
		/// Weight in the fund, as a fraction.
		public let weight: Double

		/// Creates a holding.
		///
		/// - Parameters:
		///   - symbol: Symbol, or `nil` if the position has none.
		///   - description: Name of the holding.
		///   - weight: Weight in the fund, as a fraction.
		public init(symbol: String?, description: String, weight: Double) {
			self.symbol = symbol
			self.description = description
			self.weight = weight
		}

		/// Decodes a holding.
		///
		/// - Throws: `DecodingError` if the description or weight is missing, or the weight is not a number.
		public init(from decoder: any Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.symbol = try container.decodeAvailable(forKey: .symbol) { $0 }
			self.description = try container.decode(String.self, forKey: .description)
			self.weight = try container.decodeDoubleString(forKey: .weight)
		}

		/// Encodes in Alpha Vantage's shape: the weight as a string, `n/a` for a missing symbol.
		public func encode(to encoder: any Encoder) throws {
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(symbol ?? "n/a", forKey: .symbol)
			try container.encode(description, forKey: .description)
			try container.encode(plainString(weight), forKey: .weight)
		}

		private enum CodingKeys: String, CodingKey {
			case symbol
			case description
			case weight
		}
	}

	/// Net assets.
	public let netAssets: Decimal?
	/// Net expense ratio as a fraction (`0.0018` is 0.18%).
	public let netExpenseRatio: Double?
	/// Portfolio turnover as a fraction.
	public let portfolioTurnover: Double?
	/// Dividend yield as a fraction.
	public let dividendYield: Double?
	/// Date the fund started.
	public let inceptionDate: MarketDay?
	/// When the profile was last updated, as Alpha Vantage sends it, for example `2026-12-18 00:01 UTC`.
	/// See ``lastUpdatedDate`` for a `Date`.
	public let lastUpdated: String?
	/// Whether the fund is leveraged.
	public let isLeveraged: Bool?
	/// Sector allocation, in the order sent.
	public let sectors: [Sector]
	/// Holdings, in the order sent.
	public let holdings: [Holding]

	/// ``lastUpdated`` as a `Date`, interpreted in the time zone it names.
	///
	/// `nil` unless ``lastUpdated`` is exactly `YYYY-MM-DD HH:MM` followed by a time zone identifier Foundation
	/// recognizes, such as `UTC`; it never falls back to another zone.
	public var lastUpdatedDate: Date? {
		let parts = (lastUpdated ?? "").split(separator: " ", omittingEmptySubsequences: false)
		guard parts.count == 3, parts[1].utf8.count == 5, let timeZone = TimeZone(identifier: String(parts[2])) else {
			return nil
		}
		return MarketDate.date(from: "\(parts[0]) \(parts[1]):00", in: timeZone)
	}

	/// Creates an ETF profile.
	///
	/// - Parameters:
	///   - netAssets: Net assets.
	///   - netExpenseRatio: Net expense ratio, as a fraction.
	///   - portfolioTurnover: Portfolio turnover, as a fraction.
	///   - dividendYield: Dividend yield, as a fraction.
	///   - inceptionDate: Date the fund started.
	///   - lastUpdated: Last update, as `YYYY-MM-DD HH:MM <time zone>`.
	///   - isLeveraged: Whether the fund is leveraged.
	///   - sectors: Sector allocation.
	///   - holdings: Holdings.
	public init(netAssets: Decimal?, netExpenseRatio: Double?, portfolioTurnover: Double?, dividendYield: Double?,
	            inceptionDate: MarketDay?, lastUpdated: String?, isLeveraged: Bool?, sectors: [Sector], holdings: [Holding])
	{
		self.netAssets = netAssets
		self.netExpenseRatio = netExpenseRatio
		self.portfolioTurnover = portfolioTurnover
		self.dividendYield = dividendYield
		self.inceptionDate = inceptionDate
		self.lastUpdated = lastUpdated
		self.isLeveraged = isLeveraged
		self.sectors = sectors
		self.holdings = holdings
	}

	/// Decodes a response; numbers arrive as strings.
	///
	/// - Throws: `DecodingError` if the sectors or holdings are missing, or a value that is present is malformed.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		let double: (String) -> Double? = { NumberString.decimal($0)?.doubleValue }
		self.netAssets = try container.decodeAvailable(forKey: .netAssets, NumberString.decimal)
		self.netExpenseRatio = try container.decodeAvailable(forKey: .netExpenseRatio, double)
		self.portfolioTurnover = try container.decodeAvailable(forKey: .portfolioTurnover, double)
		self.dividendYield = try container.decodeAvailable(forKey: .dividendYield, double)
		self.inceptionDate = try container.decodeAvailable(forKey: .inceptionDate) { MarketDay($0) }
		self.lastUpdated = try container.decodeAvailable(forKey: .lastUpdated) { $0 }
		self.isLeveraged = try container.decodeAvailable(forKey: .isLeveraged) { ["YES": true, "NO": false][$0] }
		self.sectors = try container.decode([Sector].self, forKey: .sectors)
		self.holdings = try container.decode([Holding].self, forKey: .holdings)
	}

	/// Encodes in Alpha Vantage's shape: numbers as strings, `n/a` for a missing value.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(netAssets?.description ?? "n/a", forKey: .netAssets)
		try container.encode(netExpenseRatio.map(plainString) ?? "n/a", forKey: .netExpenseRatio)
		try container.encode(portfolioTurnover.map(plainString) ?? "n/a", forKey: .portfolioTurnover)
		try container.encode(dividendYield.map(plainString) ?? "n/a", forKey: .dividendYield)
		try container.encode(inceptionDate?.rawValue ?? "n/a", forKey: .inceptionDate)
		try container.encode(lastUpdated ?? "n/a", forKey: .lastUpdated)
		try container.encode(isLeveraged.map { $0 ? "YES" : "NO" } ?? "n/a", forKey: .isLeveraged)
		try container.encode(sectors, forKey: .sectors)
		try container.encode(holdings, forKey: .holdings)
	}

	private enum CodingKeys: String, CodingKey {
		case netAssets = "net_assets"
		case netExpenseRatio = "net_expense_ratio"
		case portfolioTurnover = "portfolio_turnover"
		case dividendYield = "dividend_yield"
		case inceptionDate = "inception_date"
		case lastUpdated = "last_updated"
		case isLeveraged = "leveraged"
		case sectors
		case holdings
	}
}

/// Formats without an exponent, which `Double`'s description uses for small values and decoding rejects.
private func plainString(_ value: Double) -> String {
	Decimal(string: "\(value)")?.description ?? "\(value)"
}

private extension KeyedDecodingContainer {
	/// Decodes a string at `key` with `parse`, or returns `nil` if Alpha Vantage has no value for it.
	///
	/// - Throws: `DecodingError.dataCorrupted` if there is a value and `parse` rejects it.
	func decodeAvailable<T>(forKey key: Key, _ parse: (String) -> T?) throws -> T? {
		guard let string = try decodeIfPresent(String.self, forKey: key), !["", "n/a", "None", "-"].contains(string) else {
			return nil
		}
		guard let value = parse(string) else {
			throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not a valid \(T.self): \(string)")
		}
		return value
	}
}
