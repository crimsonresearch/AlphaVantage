//
//  CurrencyExchangeRate.swift
//

import Foundation

/// The realtime exchange rate between two currencies, physical or digital, from `CURRENCY_EXCHANGE_RATE`.
public struct CurrencyExchangeRate: Codable, Hashable, Sendable {
  /// Source currency code, for example `BTC` or `USD`.
  public let fromCode: String
  /// Source currency name, for example `Bitcoin`.
  public let fromName: String
  /// Destination currency code, for example `EUR`.
  public let toCode: String
  /// Destination currency name, for example `Euro`.
  public let toName: String
  /// Units of the destination currency per unit of the source currency.
  public let rate: Decimal
  /// When the rate was taken, in ``timeZone``.
  public let lastRefreshed: MarketTimestamp
  /// The time zone of ``lastRefreshed``, usually UTC.
  public let timeZone: TimeZone
  /// Bid price. `nil` when Alpha Vantage has none.
  public let bidPrice: Decimal?
  /// Ask price. `nil` when Alpha Vantage has none.
  public let askPrice: Decimal?

  /// Creates an exchange rate.
  ///
  /// - Parameters:
  ///   - fromCode: Source currency code.
  ///   - fromName: Source currency name.
  ///   - toCode: Destination currency code.
  ///   - toName: Destination currency name.
  ///   - rate: Units of the destination currency per unit of the source currency.
  ///   - lastRefreshed: When the rate was taken.
  ///   - timeZone: The time zone of `lastRefreshed`.
  ///   - bidPrice: Bid price.
  ///   - askPrice: Ask price.
  public init(fromCode: String, fromName: String, toCode: String, toName: String, rate: Decimal, lastRefreshed: MarketTimestamp,
              timeZone: TimeZone, bidPrice: Decimal?, askPrice: Decimal?)
  {
    self.fromCode = fromCode
    self.fromName = fromName
    self.toCode = toCode
    self.toName = toName
    self.rate = rate
    self.lastRefreshed = lastRefreshed
    self.timeZone = timeZone
    self.bidPrice = bidPrice
    self.askPrice = askPrice
  }

  /// Reads Alpha Vantage's `Realtime Currency Exchange Rate` object.
  ///
  /// - Throws: `DecodingError` if a field other than bid or ask is missing, a key isn't numbered, the time zone is
  ///   unknown, or a number or timestamp is malformed.
  static func decode(from data: Data) throws -> CurrencyExchangeRate {
    let object = try JSONDecoder().decode([String: [String: String]].self, from: data)
    guard let raw = object["Realtime Currency Exchange Rate"] else {
      throw NumberedTimeSeries.corrupted("No Realtime Currency Exchange Rate object")
    }
    var fields: [String: String] = [:]
    for (key, value) in raw {
      guard let match = key.wholeMatch(of: /\d+\. (.+)/) else {
        throw NumberedTimeSeries.corrupted("Key is not numbered: \(key)")
      }
      fields[String(match.1)] = value
    }
    func required(_ label: String) throws -> String {
      guard let value = fields[label], !value.isEmpty else {
        throw NumberedTimeSeries.corrupted("No \(label)")
      }
      return value
    }
    func price(_ label: String) throws -> Decimal? {
      guard let value = fields[label], !["", "-", "None", "n/a"].contains(value) else {
        return nil
      }
      return try NumberedTimeSeries.decimal(value, field: label, timestamp: "exchange rate")
    }
    let lastRefreshedText = try required("Last Refreshed")
    guard let lastRefreshed = MarketTimestamp(lastRefreshedText) else {
      throw NumberedTimeSeries.corrupted("Last Refreshed is not a timestamp: \(lastRefreshedText)")
    }
    let zoneName = try required("Time Zone")
    guard let timeZone = MarketDate.timeZone(named: zoneName) else {
      throw NumberedTimeSeries.corrupted("Unknown time zone \(zoneName)")
    }
    return try CurrencyExchangeRate(
      fromCode: required("From_Currency Code"), fromName: required("From_Currency Name"),
      toCode: required("To_Currency Code"), toName: required("To_Currency Name"),
      rate: NumberedTimeSeries.decimal(required("Exchange Rate"), field: "Exchange Rate", timestamp: lastRefreshed),
      lastRefreshed: lastRefreshed, timeZone: timeZone, bidPrice: price("Bid Price"), askPrice: price("Ask Price")
    )
  }
}
