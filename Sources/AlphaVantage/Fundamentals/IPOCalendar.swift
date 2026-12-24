//
//  IPOCalendar.swift
//

import Foundation

/// An initial public offering expected in the next three months, from `IPO_CALENDAR`.
public struct UpcomingIPO: Codable, Hashable, Sendable {
  /// Ticker symbol the security will trade under.
  public let symbol: String
  /// Security name. `nil` when Alpha Vantage sends none.
  public let name: String?
  /// Expected first trading day.
  public let ipoDate: MarketDay
  /// Low end of the offering price range, in ``currency``. Alpha Vantage sends `0` when no range is set, which is
  /// usual for ETFs; that is kept as `0`. `nil` when the field is empty.
  public let priceRangeLow: Decimal?
  /// High end of the offering price range, in ``currency``. As for ``priceRangeLow``, `0` when no range is set.
  public let priceRangeHigh: Decimal?
  /// Currency code of the price range, for example `USD`.
  public let currency: String
  /// Exchange, for example `NYSE`.
  public let exchange: String

  /// Creates an upcoming IPO.
  ///
  /// - Parameters:
  ///   - symbol: Ticker symbol.
  ///   - name: Security name.
  ///   - ipoDate: Expected first trading day.
  ///   - priceRangeLow: Low end of the offering price range.
  ///   - priceRangeHigh: High end of the offering price range.
  ///   - currency: Currency code of the price range.
  ///   - exchange: Exchange.
  public init(symbol: String, name: String?, ipoDate: MarketDay, priceRangeLow: Decimal?, priceRangeHigh: Decimal?,
              currency: String, exchange: String)
  {
    self.symbol = symbol
    self.name = name
    self.ipoDate = ipoDate
    self.priceRangeLow = priceRangeLow
    self.priceRangeHigh = priceRangeHigh
    self.currency = currency
    self.exchange = exchange
  }

  static let csvColumns = ["symbol", "name", "ipoDate", "priceRangeLow", "priceRangeHigh", "currency", "exchange"]

  /// Reads an upcoming IPO from an `IPO_CALENDAR` CSV row.
  ///
  /// - Throws: `DecodingError` if the symbol, date, currency or exchange is missing, or a value that is present
  ///   is malformed.
  init(row: CSVTable.Row) throws {
    self.symbol = try row.required("symbol") { $0 }
    self.name = try row.available("name")
    self.ipoDate = try row.required("ipoDate") { MarketDay($0) }
    self.priceRangeLow = try row.available("priceRangeLow", NumberString.decimal)
    self.priceRangeHigh = try row.available("priceRangeHigh", NumberString.decimal)
    self.currency = try row.required("currency") { $0 }
    self.exchange = try row.required("exchange") { $0 }
  }
}
