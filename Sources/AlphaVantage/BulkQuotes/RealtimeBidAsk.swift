//
//  RealtimeBidAsk.swift
//

import Foundation

/// Top-of-book bid and ask for one US-traded symbol, from `REALTIME_BULK_BID_ASK_PRICES`.
public struct RealtimeBidAsk: Codable, Hashable, Sendable {
  /// Ticker symbol.
  public let symbol: String
  /// Time of the quote, parsed in US/Eastern.
  public let timestamp: Date
  /// Best bid price.
  public let bidPrice: Decimal
  /// Size at the best bid.
  public let bidSize: Int64
  /// Best ask price.
  public let askPrice: Decimal
  /// Size at the best ask.
  public let askSize: Int64

  /// Creates a bid/ask quote.
  ///
  /// - Parameters:
  ///   - symbol: Ticker symbol.
  ///   - timestamp: Time of the quote.
  ///   - bidPrice: Best bid price.
  ///   - bidSize: Size at the best bid.
  ///   - askPrice: Best ask price.
  ///   - askSize: Size at the best ask.
  public init(symbol: String, timestamp: Date, bidPrice: Decimal, bidSize: Int64, askPrice: Decimal, askSize: Int64) {
    self.symbol = symbol
    self.timestamp = timestamp
    self.bidPrice = bidPrice
    self.bidSize = bidSize
    self.askPrice = askPrice
    self.askSize = askSize
  }

  /// Ask price minus bid price.
  public var spread: Decimal {
    askPrice - bidPrice
  }

  /// Decodes a bid/ask quote from Alpha Vantage's string-valued fields.
  ///
  /// - Throws: `DecodingError` if a field is missing or a number or the timestamp is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    // US-traded symbols only; Alpha Vantage reports US market times in US/Eastern.
    self.timestamp = try container.decodeMarketDate(forKey: .timestamp, in: MarketDate.defaultTimeZone)
    self.bidPrice = try container.decodeDecimalString(forKey: .bidPrice)
    self.bidSize = try container.decodeInt64String(forKey: .bidSize)
    self.askPrice = try container.decodeDecimalString(forKey: .askPrice)
    self.askSize = try container.decodeInt64String(forKey: .askSize)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case timestamp
    case bidPrice = "bid_price"
    case bidSize = "bid_size"
    case askPrice = "ask_price"
    case askSize = "ask_size"
  }
}
