//
//  GlobalMarketStatus.swift
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation

public struct GlobalMarketStatus: Codable, Hashable, Sendable {
  public let endpoint: String
  public let markets: [Market]

  public init(endpoint: String, markets: [Market]) {
    self.endpoint = endpoint
    self.markets = markets
  }

  public struct Market: Codable, Hashable, Sendable {
    /// Whether a venue is trading.
    public enum Status: String, Codable, Hashable, CaseIterable, Sendable {
      case open
      case closed
    }

    /// The asset class a venue trades.
    public enum MarketType: String, Codable, Hashable, CaseIterable, Sendable {
      case equity = "Equity"
      case forex = "Forex"
      case cryptocurrency = "Cryptocurrency"
    }

    /// Asset class. Decoding throws for a type Alpha Vantage adds that this enum doesn't know.
    public let marketType: MarketType
    public let region: String
    public let primaryExchanges: String
    /// Opening time, `HH:MM` in the venue's local time.
    public let localOpen: String
    /// Closing time, `HH:MM` in the venue's local time.
    public let localClose: String
    /// Open or closed now. Decoding throws for any other value.
    public let currentStatus: Status
    /// Extra detail such as a lunch break; empty when there is none.
    public let notes: String

    /// Whether the venue is open now.
    public var isOpen: Bool {
      currentStatus == .open
    }

    public init(marketType: MarketType, region: String, primaryExchanges: String, localOpen: String, localClose: String, currentStatus: Status, notes: String) {
      self.marketType = marketType
      self.region = region
      self.primaryExchanges = primaryExchanges
      self.localOpen = localOpen
      self.localClose = localClose
      self.currentStatus = currentStatus
      self.notes = notes
    }

    private enum CodingKeys: String, CodingKey {
      case marketType = "market_type"
      case region
      case primaryExchanges = "primary_exchanges"
      case localOpen = "local_open"
      case localClose = "local_close"
      case currentStatus = "current_status"
      case notes
    }
  }
}
