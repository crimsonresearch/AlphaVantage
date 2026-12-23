//
//  DailyAdjustedQuote.swift
//

import Foundation

/// One day of a ``TimeSeriesDailyAdjusted``: raw OHLCV plus adjusted close and split/dividend events.
public struct DailyAdjustedQuote: Codable, Hashable, Sendable {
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
  /// Shares traded.
  public let volume: Int64
  /// Dividend paid on this day; `0` when none.
  public let dividendAmount: Decimal
  /// Split ratio applied on this day; `1` when none.
  public let splitCoefficient: Decimal

  /// Creates a daily adjusted bar.
  ///
  /// - Parameters:
  ///   - open: Raw open.
  ///   - high: Raw high.
  ///   - low: Raw low.
  ///   - close: Raw close.
  ///   - adjustedClose: Close adjusted for splits and dividends.
  ///   - volume: Shares traded.
  ///   - dividendAmount: Dividend paid on this day.
  ///   - splitCoefficient: Split ratio applied on this day.
  public init(open: Decimal, high: Decimal, low: Decimal, close: Decimal, adjustedClose: Decimal, volume: Int64,
              dividendAmount: Decimal, splitCoefficient: Decimal)
  {
    self.open = open
    self.high = high
    self.low = low
    self.close = close
    self.adjustedClose = adjustedClose
    self.volume = volume
    self.dividendAmount = dividendAmount
    self.splitCoefficient = splitCoefficient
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
    self.splitCoefficient = try container.decodeDecimalString(forKey: .splitCoefficient)
  }

  private enum CodingKeys: String, CodingKey {
    case open = "1. open"
    case high = "2. high"
    case low = "3. low"
    case close = "4. close"
    case adjustedClose = "5. adjusted close"
    case volume = "6. volume"
    case dividendAmount = "7. dividend amount"
    case splitCoefficient = "8. split coefficient"
  }
}
