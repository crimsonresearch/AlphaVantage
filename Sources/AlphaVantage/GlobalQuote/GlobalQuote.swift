//
//  GlobalQuote.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation

public struct GlobalQuoteResponse: Codable, Hashable, Sendable {
  public let globalQuote: GlobalQuote

  public init(globalQuote: GlobalQuote) {
    self.globalQuote = globalQuote
  }

  private enum CodingKeys: String, CodingKey {
    case globalQuote = "Global Quote"
  }
}

public struct GlobalQuote: Codable, Hashable, Sendable {
  public let symbol: String
  public let open: Decimal
  public let high: Decimal
  public let low: Decimal
  public let price: Decimal
  public let volume: Int64
  /// The trading day the quote is for.
  public let latestTradingDay: MarketDay
  public let previousClose: Decimal
  public let change: Decimal
  /// Change as a fraction of the previous close: `"0.2501%"` decodes as `0.002501`.
  public let changePercent: Double

  public init(symbol: String, open: Decimal, high: Decimal, low: Decimal, price: Decimal, volume: Int64, latestTradingDay: MarketDay,
              previousClose: Decimal, change: Decimal, changePercent: Double)
  {
    self.symbol = symbol
    self.open = open
    self.high = high
    self.low = low
    self.price = price
    self.volume = volume
    self.latestTradingDay = latestTradingDay
    self.previousClose = previousClose
    self.change = change
    self.changePercent = changePercent
  }

  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.open = try container.decodeDecimalString(forKey: .open)
    self.high = try container.decodeDecimalString(forKey: .high)
    self.low = try container.decodeDecimalString(forKey: .low)
    self.price = try container.decodeDecimalString(forKey: .price)
    self.volume = try container.decodeInt64String(forKey: .volume)
    self.latestTradingDay = try container.decode(MarketDay.self, forKey: .latestTradingDay)
    self.previousClose = try container.decodeDecimalString(forKey: .previousClose)
    self.change = try container.decodeDecimalString(forKey: .change)
    // Alpha Vantage sends "0.2501%"; the encoded model holds the fraction, 0.002501.
    self.changePercent = try container.decodeString(Double.self, forKey: .changePercent, expected: "a percentage") {
      NumberString.percentagePoints($0).map { ($0 / 100).doubleValue }
    }
  }

  private enum CodingKeys: String, CodingKey {
    case symbol = "01. symbol"
    case open = "02. open"
    case high = "03. high"
    case low = "04. low"
    case price = "05. price"
    case volume = "06. volume"
    case latestTradingDay = "07. latest trading day"
    case previousClose = "08. previous close"
    case change = "09. change"
    case changePercent = "10. change percent"
  }
}
