//
//  PreciousMetalSpotPrice.swift
//

import Foundation

/// The live spot price of gold or silver, from `GOLD_SILVER_SPOT`.
public struct PreciousMetalSpotPrice: Codable, Hashable, Sendable {
  /// The quoted pair, for example `XAGUSD`.
  public let nominal: String
  /// When the price was taken.
  ///
  /// Alpha Vantage sends `YYYY-MM-DD HH:MM:SS` without a time zone; it is read as UTC, which matches what the API
  /// has been observed to send.
  public let timestamp: Date
  /// Price per troy ounce, in the pair's quote currency.
  public let price: Decimal

  /// Creates a spot price.
  ///
  /// - Parameters:
  ///   - nominal: The quoted pair.
  ///   - timestamp: When the price was taken.
  ///   - price: Price per troy ounce.
  public init(nominal: String, timestamp: Date, price: Decimal) {
    self.nominal = nominal
    self.timestamp = timestamp
    self.price = price
  }

  /// Decodes a spot price; the price arrives as a string.
  ///
  /// - Throws: `DecodingError` if a field is missing, the timestamp isn't `YYYY-MM-DD HH:MM:SS`, or the price isn't
  ///   a number.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.nominal = try container.decode(String.self, forKey: .nominal)
    let timestamp = try container.decode(String.self, forKey: .timestamp)
    guard let date = UTCTimestamp.date(from: timestamp) else {
      throw DecodingError.dataCorruptedError(forKey: .timestamp, in: container, debugDescription: "Not a timestamp: \(timestamp)")
    }
    self.timestamp = date
    self.price = try container.decodeDecimalString(forKey: .price)
  }

  /// Encodes in Alpha Vantage's shape: the timestamp as `YYYY-MM-DD HH:MM:SS` in UTC and the price as a string.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(nominal, forKey: .nominal)
    try container.encode(UTCTimestamp.string(from: timestamp), forKey: .timestamp)
    try container.encode(price.description, forKey: .price)
  }

  private enum CodingKeys: String, CodingKey {
    case nominal
    case timestamp
    case price
  }
}
