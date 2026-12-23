//
//  RealtimeBulkQuote.swift
//

import Foundation

/// A realtime quote for one US-traded symbol, from `REALTIME_BULK_QUOTES`.
///
/// Currency values are `Decimal`; percentages are `Double` in percentage points (`"0.3456"` is 0.3456%).
public struct RealtimeBulkQuote: Codable, Hashable, Sendable {
  /// Ticker symbol.
  public let symbol: String
  /// Time of the quote, parsed in US/Eastern.
  public let timestamp: Date
  /// Regular-session open.
  public let open: Decimal
  /// Regular-session high.
  public let high: Decimal
  /// Regular-session low.
  public let low: Decimal
  /// Regular-session close, or the latest price during the session.
  public let close: Decimal
  /// Shares traded.
  public let volume: Int64
  /// Previous session's close.
  public let previousClose: Decimal
  /// `close` minus `previousClose`.
  public let change: Decimal
  /// Change from the previous close, in percentage points.
  public let changePercent: Double
  /// Latest pre-market or post-market price; `nil` when the response has none.
  public let extendedHoursQuote: Decimal?
  /// Extended-hours price minus `close`; `nil` when the response has none.
  public let extendedHoursChange: Decimal?
  /// Extended-hours change, in percentage points; `nil` when the response has none.
  public let extendedHoursChangePercent: Double?

  /// Creates a quote.
  ///
  /// - Parameters:
  ///   - symbol: Ticker symbol.
  ///   - timestamp: Time of the quote.
  ///   - open: Regular-session open.
  ///   - high: Regular-session high.
  ///   - low: Regular-session low.
  ///   - close: Regular-session close or latest price.
  ///   - volume: Shares traded.
  ///   - previousClose: Previous session's close.
  ///   - change: `close` minus `previousClose`.
  ///   - changePercent: Change in percentage points.
  ///   - extendedHoursQuote: Latest extended-hours price.
  ///   - extendedHoursChange: Extended-hours change.
  ///   - extendedHoursChangePercent: Extended-hours change in percentage points.
  public init(symbol: String, timestamp: Date, open: Decimal, high: Decimal, low: Decimal, close: Decimal, volume: Int64,
              previousClose: Decimal, change: Decimal, changePercent: Double, extendedHoursQuote: Decimal? = nil,
              extendedHoursChange: Decimal? = nil, extendedHoursChangePercent: Double? = nil)
  {
    self.symbol = symbol
    self.timestamp = timestamp
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.volume = volume
    self.previousClose = previousClose
    self.change = change
    self.changePercent = changePercent
    self.extendedHoursQuote = extendedHoursQuote
    self.extendedHoursChange = extendedHoursChange
    self.extendedHoursChangePercent = extendedHoursChangePercent
  }

  /// Decodes a quote from Alpha Vantage's string-valued fields.
  ///
  /// - Throws: `DecodingError` if a required field is missing, or any number or the timestamp is malformed.
  ///   Extended-hours fields may be missing or empty, but not malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    // US-traded symbols only; Alpha Vantage reports US market times in US/Eastern.
    self.timestamp = try container.decodeMarketDate(forKey: .timestamp, in: MarketDate.defaultTimeZone)
    self.open = try container.decodeDecimalString(forKey: .open)
    self.high = try container.decodeDecimalString(forKey: .high)
    self.low = try container.decodeDecimalString(forKey: .low)
    self.close = try container.decodeDecimalString(forKey: .close)
    self.volume = try container.decodeInt64String(forKey: .volume)
    self.previousClose = try container.decodeDecimalString(forKey: .previousClose)
    self.change = try container.decodeDecimalString(forKey: .change)
    self.changePercent = try container.decodeDoubleString(forKey: .changePercent)
    self.extendedHoursQuote = try container.decodeOptionalDecimalString(forKey: .extendedHoursQuote)
    self.extendedHoursChange = try container.decodeOptionalDecimalString(forKey: .extendedHoursChange)
    self.extendedHoursChangePercent = try container.decodeOptionalDecimalString(forKey: .extendedHoursChangePercent)?.doubleValue
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case timestamp
    case open
    case high
    case low
    case close
    case volume
    case previousClose = "previous_close"
    case change
    case changePercent = "change_percent"
    case extendedHoursQuote = "extended_hours_quote"
    case extendedHoursChange = "extended_hours_change"
    case extendedHoursChangePercent = "extended_hours_change_percent"
  }
}
