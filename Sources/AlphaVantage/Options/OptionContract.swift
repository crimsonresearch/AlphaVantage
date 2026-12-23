//
//  OptionContract.swift
//

import Foundation

/// Whether an option is a call or a put.
public enum OptionType: String, Codable, Hashable, CaseIterable, Sendable {
  case call
  case put
}

/// One US option contract from an options chain (`REALTIME_OPTIONS` or `HISTORICAL_OPTIONS`).
///
/// Prices are `Decimal`. Implied volatility and greeks are `Double`: historical chains always include them,
/// realtime chains only when greeks are requested.
public struct OptionContract: Codable, Hashable, Sendable {
  /// OCC contract ID, for example `IBM270115C00390000`.
  public let contractID: String
  /// Underlying symbol.
  public let symbol: String
  /// Expiration date.
  public let expiration: MarketDay
  /// Strike price.
  public let strike: Decimal
  /// Call or put.
  public let type: OptionType
  /// Last traded price.
  public let last: Decimal
  /// Mark price.
  public let mark: Decimal
  /// Best bid.
  public let bid: Decimal
  /// Contracts at the best bid.
  public let bidSize: Int64
  /// Best ask.
  public let ask: Decimal
  /// Contracts at the best ask.
  public let askSize: Int64
  /// Contracts traded.
  public let volume: Int64
  /// Open contracts.
  public let openInterest: Int64
  /// Trading day the quote is for.
  public let date: MarketDay
  /// Implied volatility as a fraction (`0.23766` is 23.766%), when greeks were requested.
  public let impliedVolatility: Double?
  /// Delta, when greeks were requested.
  public let delta: Double?
  /// Gamma, when greeks were requested.
  public let gamma: Double?
  /// Theta, when greeks were requested.
  public let theta: Double?
  /// Vega, when greeks were requested.
  public let vega: Double?
  /// Rho, when greeks were requested.
  public let rho: Double?

  /// Creates a contract.
  ///
  /// - Parameters:
  ///   - contractID: OCC contract ID.
  ///   - symbol: Underlying symbol.
  ///   - expiration: Expiration date.
  ///   - strike: Strike price.
  ///   - type: Call or put.
  ///   - last: Last traded price.
  ///   - mark: Mark price.
  ///   - bid: Best bid.
  ///   - bidSize: Contracts at the best bid.
  ///   - ask: Best ask.
  ///   - askSize: Contracts at the best ask.
  ///   - volume: Contracts traded.
  ///   - openInterest: Open contracts.
  ///   - date: Trading day the quote is for.
  ///   - impliedVolatility: Implied volatility as a fraction.
  ///   - delta: Delta.
  ///   - gamma: Gamma.
  ///   - theta: Theta.
  ///   - vega: Vega.
  ///   - rho: Rho.
  public init(contractID: String, symbol: String, expiration: MarketDay, strike: Decimal, type: OptionType, last: Decimal,
              mark: Decimal, bid: Decimal, bidSize: Int64, ask: Decimal, askSize: Int64, volume: Int64, openInterest: Int64,
              date: MarketDay, impliedVolatility: Double? = nil, delta: Double? = nil, gamma: Double? = nil,
              theta: Double? = nil, vega: Double? = nil, rho: Double? = nil)
  {
    self.contractID = contractID
    self.symbol = symbol
    self.expiration = expiration
    self.strike = strike
    self.type = type
    self.last = last
    self.mark = mark
    self.bid = bid
    self.bidSize = bidSize
    self.ask = ask
    self.askSize = askSize
    self.volume = volume
    self.openInterest = openInterest
    self.date = date
    self.impliedVolatility = impliedVolatility
    self.delta = delta
    self.gamma = gamma
    self.theta = theta
    self.vega = vega
    self.rho = rho
  }

  /// Decodes a contract from Alpha Vantage's string-valued fields.
  ///
  /// - Throws: `DecodingError` if a required field is missing, a date is not a real `YYYY-MM-DD` date,
  ///   `type` is not `call` or `put`, or a number is malformed. Greeks may be missing or empty, not malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.contractID = try container.decode(String.self, forKey: .contractID)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.expiration = try container.decode(MarketDay.self, forKey: .expiration)
    self.strike = try container.decodeDecimalString(forKey: .strike)
    self.type = try container.decode(OptionType.self, forKey: .type)
    self.last = try container.decodeDecimalString(forKey: .last)
    self.mark = try container.decodeDecimalString(forKey: .mark)
    self.bid = try container.decodeDecimalString(forKey: .bid)
    self.bidSize = try container.decodeInt64String(forKey: .bidSize)
    self.ask = try container.decodeDecimalString(forKey: .ask)
    self.askSize = try container.decodeInt64String(forKey: .askSize)
    self.volume = try container.decodeInt64String(forKey: .volume)
    self.openInterest = try container.decodeInt64String(forKey: .openInterest)
    self.date = try container.decode(MarketDay.self, forKey: .date)
    self.impliedVolatility = try container.decodeOptionalDecimalString(forKey: .impliedVolatility)?.doubleValue
    self.delta = try container.decodeOptionalDecimalString(forKey: .delta)?.doubleValue
    self.gamma = try container.decodeOptionalDecimalString(forKey: .gamma)?.doubleValue
    self.theta = try container.decodeOptionalDecimalString(forKey: .theta)?.doubleValue
    self.vega = try container.decodeOptionalDecimalString(forKey: .vega)?.doubleValue
    self.rho = try container.decodeOptionalDecimalString(forKey: .rho)?.doubleValue
  }

  private enum CodingKeys: String, CodingKey {
    case contractID
    case symbol
    case expiration
    case strike
    case type
    case last
    case mark
    case bid
    case bidSize = "bid_size"
    case ask
    case askSize = "ask_size"
    case volume
    case openInterest = "open_interest"
    case date
    case impliedVolatility = "implied_volatility"
    case delta
    case gamma
    case theta
    case vega
    case rho
  }
}
