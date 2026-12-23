//
//  ListedSecurity.swift
//

import Foundation

/// Whether a security is listed, for `LISTING_STATUS`.
public enum ListingState: String, Codable, Hashable, CaseIterable, Sendable {
  /// Trading on a US exchange.
  case active
  /// No longer trading.
  case delisted

  /// The status as Alpha Vantage writes it in CSV: `Active` or `Delisted`.
  var csvValue: String {
    switch self {
    case .active: "Active"
    case .delisted: "Delisted"
    }
  }
}

/// A US-listed stock or ETF, active or delisted, from `LISTING_STATUS`.
public struct ListedSecurity: Codable, Hashable, Sendable {
  /// The kind of security.
  public enum AssetType: String, Codable, Hashable, CaseIterable, Sendable {
    case stock = "Stock"
    case etf = "ETF"
  }

  /// Ticker symbol.
  public let symbol: String
  /// Security name, exactly as sent (some have trailing spaces). `nil` when Alpha Vantage sends none.
  public let name: String?
  /// Exchange, for example `NASDAQ`, `NYSE` or `NYSE ARCA`.
  public let exchange: String
  /// Stock or ETF.
  public let assetType: AssetType
  /// Day the security started trading. `nil` when Alpha Vantage sends none.
  public let ipoDate: MarketDay?
  /// Day the security stopped trading; `nil` while it is active.
  public let delistingDate: MarketDay?
  /// Active or delisted.
  public let status: ListingState

  /// Creates a listed security.
  ///
  /// - Parameters:
  ///   - symbol: Ticker symbol.
  ///   - name: Security name.
  ///   - exchange: Exchange.
  ///   - assetType: Stock or ETF.
  ///   - ipoDate: Day the security started trading.
  ///   - delistingDate: Day the security stopped trading.
  ///   - status: Active or delisted.
  public init(symbol: String, name: String?, exchange: String, assetType: AssetType, ipoDate: MarketDay?,
              delistingDate: MarketDay?, status: ListingState)
  {
    self.symbol = symbol
    self.name = name
    self.exchange = exchange
    self.assetType = assetType
    self.ipoDate = ipoDate
    self.delistingDate = delistingDate
    self.status = status
  }

  static let csvColumns = ["symbol", "name", "exchange", "assetType", "ipoDate", "delistingDate", "status"]

  /// Reads a security from a `LISTING_STATUS` CSV row.
  ///
  /// - Throws: `DecodingError` if the symbol, exchange, asset type or status is missing or unknown, or a date
  ///   that is present is malformed.
  init(row: CSVTable.Row) throws {
    self.symbol = try row.required("symbol") { $0 }
    self.name = try row.available("name")
    self.exchange = try row.required("exchange") { $0 }
    self.assetType = try row.required("assetType") { AssetType(rawValue: $0) }
    self.ipoDate = try row.available("ipoDate") { MarketDay($0) }
    self.delistingDate = try row.available("delistingDate") { MarketDay($0) }
    self.status = try row.required("status") { value in ListingState.allCases.first { $0.csvValue == value } }
  }
}
