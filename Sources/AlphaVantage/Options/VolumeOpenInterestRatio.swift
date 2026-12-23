//
//  VolumeOpenInterestRatio.swift
//

import Foundation

/// Volume-to-open-interest ratios for each contract in a symbol's option chain, from
/// `REALTIME_VOLUME_OPEN_INTEREST_RATIO` or `HISTORICAL_VOLUME_OPEN_INTEREST_RATIO`.
///
/// A high ratio (volume much larger than open interest) suggests heavy trading relative to existing
/// positions; a low ratio suggests positions are mostly being held. Ratios are `Double`: they are not currency.
public struct VolumeOpenInterestRatio: Codable, Hashable, Sendable {
  /// One contract's ratio.
  public struct Contract: Codable, Hashable, Sendable {
    /// OCC contract ID, for example `NVDA261123C00085000`.
    public let contractID: String
    /// Underlying symbol.
    public let symbol: String
    /// Expiration date.
    public let expiration: MarketDay
    /// Strike price.
    public let strike: Decimal
    /// Call or put.
    public let type: OptionType
    /// Trading day the ratio is for.
    public let date: MarketDay
    /// Volume divided by open interest. `nil` when Alpha Vantage reports none, typically because the
    /// contract has no open interest. `0` means no volume.
    public let ratio: Double?

    /// Creates a contract ratio.
    ///
    /// - Parameters:
    ///   - contractID: OCC contract ID.
    ///   - symbol: Underlying symbol.
    ///   - expiration: Expiration date.
    ///   - strike: Strike price.
    ///   - type: Call or put.
    ///   - date: Trading day the ratio is for.
    ///   - ratio: Volume divided by open interest, if reported.
    public init(contractID: String, symbol: String, expiration: MarketDay, strike: Decimal, type: OptionType,
                date: MarketDay, ratio: Double?)
    {
      self.contractID = contractID
      self.symbol = symbol
      self.expiration = expiration
      self.strike = strike
      self.type = type
      self.date = date
      self.ratio = ratio
    }

    /// Decodes a contract ratio.
    ///
    /// - Throws: `DecodingError` if a field is missing, a date or `type` is invalid, the strike is not a
    ///   number, or a ratio that is present (not `null` or empty) is not a number.
    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.contractID = try container.decode(String.self, forKey: .contractID)
      self.symbol = try container.decode(String.self, forKey: .symbol)
      self.expiration = try container.decode(MarketDay.self, forKey: .expiration)
      self.strike = try container.decodeDecimalString(forKey: .strike)
      self.type = try container.decode(OptionType.self, forKey: .type)
      self.date = try container.decode(MarketDay.self, forKey: .date)
      self.ratio = try container.decodeOptionalDecimalString(forKey: .ratio)?.doubleValue
    }

    /// Encodes in Alpha Vantage's shape: strings for numbers, `null` for a missing ratio.
    public func encode(to encoder: any Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(contractID, forKey: .contractID)
      try container.encode(symbol, forKey: .symbol)
      try container.encode(expiration, forKey: .expiration)
      try container.encode("\(strike)", forKey: .strike)
      try container.encode(type, forKey: .type)
      try container.encode(date, forKey: .date)
      try container.encode(ratio.map { String($0) }, forKey: .ratio)
    }

    private enum CodingKeys: String, CodingKey {
      case contractID
      case symbol
      case expiration
      case strike
      case type
      case date
      case ratio = "volume_open_interest_ratio"
    }
  }

  /// Underlying symbol.
  public let symbol: String
  /// Trading day the ratios are for. Present for `HISTORICAL_VOLUME_OPEN_INTEREST_RATIO`; `nil` for realtime.
  public let date: MarketDay?
  /// Every contract in the chain, sorted by expiration and then strike.
  public let contracts: [Contract]

  /// Creates a set of ratios.
  ///
  /// - Parameters:
  ///   - symbol: Underlying symbol.
  ///   - date: Trading day the ratios are for, for historical ratios.
  ///   - contracts: Contract ratios.
  public init(symbol: String, date: MarketDay? = nil, contracts: [Contract]) {
    self.symbol = symbol
    self.date = date
    self.contracts = contracts
  }

  /// Decodes a ratio response.
  ///
  /// - Throws: `DecodingError` if `symbol` or `data` is missing, `date` is present but malformed, or a contract
  ///   fails to decode.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.date = try container.decodeIfPresent(MarketDay.self, forKey: .date)
    self.contracts = try container.decode([Contract].self, forKey: .contracts)
  }

  /// Encodes in Alpha Vantage's shape; `date` only when set.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(symbol, forKey: .symbol)
    try container.encodeIfPresent(date, forKey: .date)
    try container.encode(contracts, forKey: .contracts)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case date
    case contracts = "data"
  }
}
