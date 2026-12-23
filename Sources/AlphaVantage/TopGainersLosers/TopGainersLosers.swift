//
//  TopGainersLosers.swift
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation

public struct TopGainersLosers: Codable, Hashable, Sendable {
  public let metadata: String
  /// When the lists were last updated. Alpha Vantage sends it with its time zone, for example
  /// `2026-11-23 16:15:59 US/Eastern`; it encodes as the same instant in UTC.
  public let lastUpdated: Date
  public let gainers: [Ticker]
  public let losers: [Ticker]
  public let mostActivelyTraded: [Ticker]

  public init(metadata: String, lastUpdated: Date, gainers: [Ticker], losers: [Ticker], mostActivelyTraded: [Ticker]) {
    self.metadata = metadata
    self.lastUpdated = lastUpdated
    self.gainers = gainers
    self.losers = losers
    self.mostActivelyTraded = mostActivelyTraded
  }

  /// Decodes Alpha Vantage's response.
  ///
  /// - Throws: `DecodingError` if a field is missing or malformed, including a `last_updated` that isn't
  ///   `YYYY-MM-DD HH:MM[:SS]` followed by a known time zone.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.metadata = try container.decode(String.self, forKey: .metadata)
    self.lastUpdated = try container.decodeString(Date.self, forKey: .lastUpdated, expected: "a timestamp with a time zone",
                                                  MarketDate.zonedDate(from:))
    self.gainers = try container.decode([Ticker].self, forKey: .gainers)
    self.losers = try container.decode([Ticker].self, forKey: .losers)
    self.mostActivelyTraded = try container.decode([Ticker].self, forKey: .mostActivelyTraded)
  }

  /// Encodes in Alpha Vantage's shape, with `last_updated` in UTC.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(metadata, forKey: .metadata)
    try container.encode(MarketDate.zonedString(from: lastUpdated), forKey: .lastUpdated)
    try container.encode(gainers, forKey: .gainers)
    try container.encode(losers, forKey: .losers)
    try container.encode(mostActivelyTraded, forKey: .mostActivelyTraded)
  }

  public struct Ticker: Codable, Hashable, Sendable {
    public let ticker: String
    public let price: Decimal
    public let changeAmount: Decimal
    /// Change in percentage points: `"201.3333%"` decodes as `201.3333`.
    public let changePercentage: Double
    public let volume: Int64

    public init(ticker: String, price: Decimal, changeAmount: Decimal, changePercentage: Double, volume: Int64) {
      self.ticker = ticker
      self.price = price
      self.changeAmount = changeAmount
      self.changePercentage = changePercentage
      self.volume = volume
    }

    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.ticker = try container.decode(String.self, forKey: .ticker)
      self.price = try container.decodeDecimalString(forKey: .price)
      self.changeAmount = try container.decodeDecimalString(forKey: .changeAmount)
      self.changePercentage = try container.decodePercentagePointsString(forKey: .changePercentage).doubleValue
      self.volume = try container.decodeInt64String(forKey: .volume)
    }

    private enum CodingKeys: String, CodingKey {
      case ticker
      case price
      case changeAmount = "change_amount"
      case changePercentage = "change_percentage"
      case volume
    }
  }

  private enum CodingKeys: String, CodingKey {
    case metadata
    case lastUpdated = "last_updated"
    case gainers = "top_gainers"
    case losers = "top_losers"
    case mostActivelyTraded = "most_actively_traded"
  }
}
