//
//  TopGainersLosers.swift
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation

public struct TopGainersLosers: Codable, Hashable, Sendable {
  public let metadata: String
  /// When the lists were last updated, as Alpha Vantage sends it: `YYYY-MM-DD HH:MM:SS <time zone>`,
  /// for example `2026-11-23 16:15:59 US/Eastern`. See ``lastUpdatedDate`` for a `Date`.
  public let lastUpdated: String
  public let gainers: [Ticker]
  public let losers: [Ticker]
  public let mostActivelyTraded: [Ticker]

  public init(metadata: String, lastUpdated: String, gainers: [Ticker], losers: [Ticker], mostActivelyTraded: [Ticker]) {
    self.metadata = metadata
    self.lastUpdated = lastUpdated
    self.gainers = gainers
    self.losers = losers
    self.mostActivelyTraded = mostActivelyTraded
  }

  /// ``lastUpdated`` as a `Date`, interpreted in the time zone it names.
  ///
  /// `nil` unless ``lastUpdated`` is exactly `YYYY-MM-DD HH:MM:SS` followed by a time zone identifier
  /// Foundation recognizes, such as `US/Eastern`; it never falls back to another zone.
  public var lastUpdatedDate: Date? {
    let parts = lastUpdated.split(separator: " ", omittingEmptySubsequences: false)
    guard parts.count == 3, parts[1].utf8.count == 8, let timeZone = TimeZone(identifier: String(parts[2])) else {
      return nil
    }
    return MarketDate.date(from: "\(parts[0]) \(parts[1])", in: timeZone)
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
