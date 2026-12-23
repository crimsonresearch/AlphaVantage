//
//  Politician.swift
//

import Foundation
import HTTPRequestable

/// A member of the US Congress, past or present, from `POLITICIAN_METADATA`.
public struct Politician: Codable, Hashable, Sendable {
	/// Bioguide ID, for example `S000510`; ``AlphaVantage/congressTrades(symbol:bioguideID:)`` takes it.
	public let bioguideID: String
	/// Display name, for example `Adam B. Schiff`.
	public let displayName: String
	/// Lower-case name variants used to match filings, for example `adam schiff`.
	public let aliases: [String]
	/// Current or latest chamber.
	public let chamber: CongressTrade.Chamber
	/// Two-letter state code, for example `CA`.
	public let state: String
	/// House district, for example `30`; `nil` for senators.
	public let district: String?
	/// Party as Alpha Vantage sends it: usually `R`, `D` or `I`, but full names such as `Libertarian` occur.
	public let party: String
	/// Terms served, in the order sent: latest first.
	public let terms: [Term]

	/// One term in Congress.
	public struct Term: Codable, Hashable, Sendable {
		/// The chamber.
		public let chamber: CongressTrade.Chamber
		/// Two-letter state code.
		public let state: String
		/// House district; `nil` for Senate terms.
		public let district: String?
		/// First day of the term.
		public let startDate: MarketDay
		/// Last day of the term; for a current term, the day it is due to end.
		public let endDate: MarketDay

		/// Creates a term.
		///
		/// - Parameters:
		///   - chamber: The chamber.
		///   - state: Two-letter state code.
		///   - district: House district.
		///   - startDate: First day of the term.
		///   - endDate: Last day of the term.
		public init(chamber: CongressTrade.Chamber, state: String, district: String?, startDate: MarketDay, endDate: MarketDay) {
			self.chamber = chamber
			self.state = state
			self.district = district
			self.startDate = startDate
			self.endDate = endDate
		}

		/// Decodes a term; the chamber arrives in lower case.
		///
		/// - Throws: `DecodingError` if a field other than the district is missing, or the chamber or a date is malformed.
		public init(from decoder: any Decoder) throws {
			let container = try decoder.container(keyedBy: CodingKeys.self)
			self.chamber = try Politician.decodeChamber(from: container, forKey: .chamber)
			self.state = try container.decode(String.self, forKey: .state)
			self.district = try container.decodeIfPresent(String.self, forKey: .district)
			self.startDate = try container.decode(MarketDay.self, forKey: .startDate)
			self.endDate = try container.decode(MarketDay.self, forKey: .endDate)
		}

		/// Encodes in Alpha Vantage's shape: the chamber in lower case and `null` for no district.
		public func encode(to encoder: any Encoder) throws {
			var container = encoder.container(keyedBy: CodingKeys.self)
			try container.encode(chamber.rawValue.lowercased(), forKey: .chamber)
			try container.encode(state, forKey: .state)
			try container.encode(district, forKey: .district)
			try container.encode(startDate, forKey: .startDate)
			try container.encode(endDate, forKey: .endDate)
		}

		private enum CodingKeys: String, CodingKey {
			case chamber
			case state
			case district
			case startDate = "start_date"
			case endDate = "end_date"
		}
	}

	/// Creates a politician.
	///
	/// - Parameters:
	///   - bioguideID: Bioguide ID.
	///   - displayName: Display name.
	///   - aliases: Name variants.
	///   - chamber: Current or latest chamber.
	///   - state: Two-letter state code.
	///   - district: House district.
	///   - party: Party.
	///   - terms: Terms served.
	public init(bioguideID: String, displayName: String, aliases: [String], chamber: CongressTrade.Chamber, state: String,
	            district: String?, party: String, terms: [Term])
	{
		self.bioguideID = bioguideID
		self.displayName = displayName
		self.aliases = aliases
		self.chamber = chamber
		self.state = state
		self.district = district
		self.party = party
		self.terms = terms
	}

	/// Decodes a politician; the chamber arrives in lower case.
	///
	/// - Throws: `DecodingError` if a field other than the district is missing, or the chamber or a term is malformed.
	public init(from decoder: any Decoder) throws {
		let container = try decoder.container(keyedBy: CodingKeys.self)
		self.bioguideID = try container.decode(String.self, forKey: .bioguideID)
		self.displayName = try container.decode(String.self, forKey: .displayName)
		self.aliases = try container.decode([String].self, forKey: .aliases)
		self.chamber = try Self.decodeChamber(from: container, forKey: .chamber)
		self.state = try container.decode(String.self, forKey: .state)
		self.district = try container.decodeIfPresent(String.self, forKey: .district)
		self.party = try container.decode(String.self, forKey: .party)
		self.terms = try container.decode([Term].self, forKey: .terms)
	}

	/// Encodes in Alpha Vantage's shape: the chamber in lower case and `null` for no district.
	public func encode(to encoder: any Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(bioguideID, forKey: .bioguideID)
		try container.encode(displayName, forKey: .displayName)
		try container.encode(aliases, forKey: .aliases)
		try container.encode(chamber.rawValue.lowercased(), forKey: .chamber)
		try container.encode(state, forKey: .state)
		try container.encode(district, forKey: .district)
		try container.encode(party, forKey: .party)
		try container.encode(terms, forKey: .terms)
	}

	/// `house` or `senate`, case ignored, as ``CongressTrade/Chamber``.
	fileprivate static func decodeChamber<Key: CodingKey>(from container: KeyedDecodingContainer<Key>,
	                                                      forKey key: Key) throws -> CongressTrade.Chamber
	{
		let value = try container.decode(String.self, forKey: key)
		guard let chamber = CongressTrade.Chamber(rawValue: value.uppercased()) else {
			throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Unknown chamber \(value)")
		}
		return chamber
	}

	private enum CodingKeys: String, CodingKey {
		case bioguideID = "bioguide_id"
		case displayName = "display_name"
		case aliases
		case chamber
		case state
		case district
		case party
		case terms
	}
}

/// `POLITICIAN_METADATA`: every member of the US Congress Alpha Vantage tracks, with their terms.
@Endpoint(queryItems: ["function": Function.politicianMetadata.rawValue])
public struct PoliticianMetadataRequest: HTTPRequestConfigurable {
	public typealias ResultType = [Politician]

	/// Creates a politician metadata request.
	public init() {}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in try JSONDecoder().decode(Response.self, from: data).politicians }
	}

	private struct Response: Decodable {
		let politicians: [Politician]
	}
}
