//
//  TechnicalIndicatorRequest.swift
//

import Foundation
import HTTPRequestable

/// Any of Alpha Vantage's 53 technical indicator functions, for example `SMA`, `MACD` or `BBANDS`, for an equity or
/// forex pair.
@Endpoint
public struct TechnicalIndicatorRequest: HTTPRequestConfigurable {
  public typealias ResultType = TechnicalIndicatorSeries

  /// Earliest month Alpha Vantage has intraday history for.
  public static let earliestMonth = YearMonth(year: 2000, month: 1)!

  /// The indicator and its parameters.
  public let indicator: TechnicalIndicator

  /// Creates a technical indicator request. Optional parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - indicator: The indicator and its parameters.
  ///   - symbol: Equity or forex pair, for example `IBM` or `USDEUR`.
  ///   - interval: Time between data points. ``TechnicalIndicator/vwap`` takes intraday intervals only.
  ///   - month: For intraday intervals, a month of history since 2000-01. Alpha Vantage defaults to the latest days.
  ///   - entitlement: `.realtime` or `.delayed` data (premium). Alpha Vantage defaults to historical data.
  /// - Throws: `AlphaVantageError.invalid` for an empty symbol, VWAP with a daily, weekly or monthly interval, a
  ///   `month` with one of those intervals or before 2000-01, or an indicator parameter out of range (see
  ///   ``TechnicalIndicator``).
  public init(indicator: TechnicalIndicator, symbol: String, interval: IndicatorInterval, month: YearMonth? = nil,
              entitlement: Entitlement? = nil) throws
  {
    let function = indicator.function.rawValue
    let symbol = symbol.trimmingCharacters(in: .whitespaces)
    guard !symbol.isEmpty else {
      throw AlphaVantageError.invalid("\(function) symbol must not be empty")
    }
    if indicator == .vwap, !interval.isIntraday {
      throw AlphaVantageError.invalid("VWAP takes an intraday interval, not \(interval.rawValue)")
    }
    self.indicator = indicator
    queryItems.append(URLQueryItem(name: "function", value: function))
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    try queryItems.append(contentsOf: indicator.queryItems())
    if let month {
      guard interval.isIntraday else {
        throw AlphaVantageError.invalid("\(function) month applies to intraday intervals, not \(interval.rawValue)")
      }
      guard month >= Self.earliestMonth else {
        throw AlphaVantageError.invalid("\(function) has intraday data from \(Self.earliestMonth), not \(month)")
      }
      queryItems.append(URLQueryItem(name: "month", value: month.rawValue))
    }
    if let entitlement {
      queryItems.append(URLQueryItem(name: "entitlement", value: entitlement.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    let fieldNames = indicator.fieldNames
    return { data in
      try TechnicalIndicatorSeries.decode(from: data, fieldNames: fieldNames)
    }
  }
}
