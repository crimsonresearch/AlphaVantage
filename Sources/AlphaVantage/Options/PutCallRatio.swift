//
//  PutCallRatio.swift
//

import Foundation

/// Put-call ratios for a symbol's option chain, overall and per expiration date, from `REALTIME_PUT_CALL_RATIO`
/// or `HISTORICAL_PUT_CALL_RATIO`.
///
/// Around `0.6` or below typically signals bullish sentiment and `1.0` or above bearish sentiment, though
/// extreme readings are often read as contrarian signals. Ratios are `Double`: they are not currency.
public struct PutCallRatio: Codable, Hashable, Sendable {
  /// Ratio for one expiration date.
  public struct Expiration: Codable, Hashable, Sendable {
    /// Expiration date.
    public let date: MarketDay
    /// Put-call ratio for contracts expiring on `date`. `nil` when Alpha Vantage reports none (`null`).
    public let ratio: Double?

    /// Creates a per-expiration ratio.
    ///
    /// - Parameters:
    ///   - date: Expiration date.
    ///   - ratio: Put-call ratio, if reported.
    public init(date: MarketDay, ratio: Double?) {
      self.date = date
      self.ratio = ratio
    }

    /// Decodes `{"date": "YYYY-MM-DD", "value": "0.37"}`. A `null` or empty value decodes as `nil`.
    ///
    /// - Throws: `DecodingError` if the date is not a real `YYYY-MM-DD` date or a present value is not a number.
    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.date = try container.decode(MarketDay.self, forKey: .date)
      self.ratio = try container.decodeOptionalDecimalString(forKey: .ratio)?.doubleValue
    }

    /// Encodes in Alpha Vantage's shape, with the ratio as a string.
    public func encode(to encoder: any Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(date, forKey: .date)
      try container.encode(ratio.map { String($0) }, forKey: .ratio)
    }

    private enum CodingKeys: String, CodingKey {
      case date
      case ratio = "value"
    }
  }

  /// Underlying symbol.
  public let symbol: String
  /// Trading day the ratios are for. Present for `HISTORICAL_PUT_CALL_RATIO`; `nil` for realtime ratios.
  public let date: MarketDay?
  /// Put-call ratio across the entire option chain.
  public let fullChain: Double
  /// Ratio per expiration date, earliest first.
  public let byExpiration: [Expiration]

  /// Creates put-call ratios.
  ///
  /// - Parameters:
  ///   - symbol: Underlying symbol.
  ///   - date: Trading day the ratios are for, for historical ratios.
  ///   - fullChain: Ratio across the entire chain.
  ///   - byExpiration: Ratio per expiration date.
  public init(symbol: String, date: MarketDay? = nil, fullChain: Double, byExpiration: [Expiration]) {
    self.symbol = symbol
    self.date = date
    self.fullChain = fullChain
    self.byExpiration = byExpiration
  }

  /// Decodes a put-call ratio response.
  ///
  /// - Throws: `DecodingError` if a field is missing, a ratio is not a number or a date is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.date = try container.decodeIfPresent(MarketDay.self, forKey: .date)
    self.fullChain = try container.decodeDoubleString(forKey: .fullChain)
    self.byExpiration = try container.decode([Expiration].self, forKey: .byExpiration)
  }

  /// Encodes in Alpha Vantage's shape, with ratios as strings.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(symbol, forKey: .symbol)
    try container.encodeIfPresent(date, forKey: .date)
    try container.encode(String(fullChain), forKey: .fullChain)
    try container.encode(byExpiration, forKey: .byExpiration)
  }

  /// The ratio for one expiration date, if listed.
  ///
  /// - Parameter date: Expiration date.
  /// - Returns: The ratio, or `nil` if `date` is not an expiration in this response or its ratio is `null`.
  public func ratio(for date: MarketDay) -> Double? {
    byExpiration.first { $0.date == date }?.ratio
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case date
    case fullChain = "put_call_ratio_full_chain"
    case byExpiration = "put_call_ratio_by_expiration"
  }
}
