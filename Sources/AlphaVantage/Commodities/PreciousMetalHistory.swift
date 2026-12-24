//
//  PreciousMetalHistory.swift
//

import Foundation

/// Historical gold or silver prices, from `GOLD_SILVER_HISTORY`.
public struct PreciousMetalHistory: Codable, Hashable, Sendable {
  /// The quoted pair, for example `XAGUSD`.
  public let nominal: String
  /// The prices, in the order sent: latest first.
  public let prices: [PreciousMetalPrice]

  /// Creates a price history.
  ///
  /// - Parameters:
  ///   - nominal: The quoted pair.
  ///   - prices: The prices.
  public init(nominal: String, prices: [PreciousMetalPrice]) {
    self.nominal = nominal
    self.prices = prices
  }

  private enum CodingKeys: String, CodingKey {
    case nominal
    case prices = "data"
  }
}

/// The price of gold or silver on one day.
public struct PreciousMetalPrice: Codable, Hashable, Sendable {
  /// The day, or the first day of the week or month.
  public let date: MarketDay
  /// Price per troy ounce, in the pair's quote currency.
  public let price: Decimal

  /// Creates a price.
  ///
  /// - Parameters:
  ///   - date: The day.
  ///   - price: Price per troy ounce.
  public init(date: MarketDay, price: Decimal) {
    self.date = date
    self.price = price
  }

  /// Decodes a price; it arrives as a string.
  ///
  /// - Throws: `DecodingError` if the date or price is missing or malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.date = try container.decode(MarketDay.self, forKey: .date)
    self.price = try container.decodeDecimalString(forKey: .price)
  }

  /// Encodes in Alpha Vantage's shape: the price as a string.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(date, forKey: .date)
    try container.encode(price.description, forKey: .price)
  }

  private enum CodingKeys: String, CodingKey {
    case date
    case price
  }
}
