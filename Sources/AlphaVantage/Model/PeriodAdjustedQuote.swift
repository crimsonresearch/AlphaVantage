//
//  PeriodAdjustedQuote.swift
//

import Foundation

/// One week or month of an adjusted series (`TIME_SERIES_WEEKLY_ADJUSTED`, `TIME_SERIES_MONTHLY_ADJUSTED`):
/// raw OHLCV plus adjusted close and the dividends paid in the period.
public struct PeriodAdjustedQuote: Codable, Hashable, Sendable {
  /// Raw (as-traded) open.
  public let open: Decimal
  /// Raw (as-traded) high.
  public let high: Decimal
  /// Raw (as-traded) low.
  public let low: Decimal
  /// Raw (as-traded) close.
  public let close: Decimal
  /// Close adjusted for splits and dividends.
  public let adjustedClose: Decimal
  /// Shares traded in the period.
  public let volume: Int64
  /// Dividends paid in the period; `0` when none.
  public let dividendAmount: Decimal

  /// Creates a period adjusted bar.
  ///
  /// - Parameters:
  ///   - open: Raw open.
  ///   - high: Raw high.
  ///   - low: Raw low.
  ///   - close: Raw close.
  ///   - adjustedClose: Close adjusted for splits and dividends.
  ///   - volume: Shares traded in the period.
  ///   - dividendAmount: Dividends paid in the period.
  public init(open: Decimal, high: Decimal, low: Decimal, close: Decimal, adjustedClose: Decimal, volume: Int64,
              dividendAmount: Decimal)
  {
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.adjustedClose = adjustedClose
    self.volume = volume
    self.dividendAmount = dividendAmount
  }

  /// Decodes a bar from Alpha Vantage's string-valued fields.
  ///
  /// - Throws: `DecodingError.dataCorrupted` if a field is not a number.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.open = try container.decodeDecimalString(forKey: .open)
    self.high = try container.decodeDecimalString(forKey: .high)
    self.low = try container.decodeDecimalString(forKey: .low)
    self.close = try container.decodeDecimalString(forKey: .close)
    self.adjustedClose = try container.decodeDecimalString(forKey: .adjustedClose)
    self.volume = try container.decodeInt64String(forKey: .volume)
    self.dividendAmount = try container.decodeDecimalString(forKey: .dividendAmount)
  }

  private enum CodingKeys: String, CodingKey {
    case open = "1. open"
    case high = "2. high"
    case low = "3. low"
    case close = "4. close"
    case adjustedClose = "5. adjusted close"
    case volume = "6. volume"
    case dividendAmount = "7. dividend amount"
  }
}
