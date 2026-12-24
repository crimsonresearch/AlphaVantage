//
//  HistoricalVolumeOpenInterestRatioRequest.swift
//

import Foundation
import HTTPRequestable

/// `HISTORICAL_VOLUME_OPEN_INTEREST_RATIO`: volume-to-open-interest ratio for every contract in a symbol's
/// option chain, on one trading day since 2008.
@Endpoint(queryItems: ["function": Function.historicalVolumeOpenInterestRatio.rawValue])
public struct HistoricalVolumeOpenInterestRatioRequest: HTTPRequestConfigurable {
  public typealias ResultType = VolumeOpenInterestRatio

  /// Creates a historical volume-to-open-interest ratio request.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `NVDA`.
  ///   - date: Trading day, from 2008-01-01. Left `nil`, it is not sent and Alpha Vantage returns the
  ///     previous trading session.
  /// - Throws: `AlphaVantageError.invalid` if `date` is before 2008-01-01.
  public init(symbol: String, date: MarketDay? = nil) throws {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let date {
      guard date >= HistoricalOptionsRequest.earliestDate else {
        throw AlphaVantageError.invalid("HISTORICAL_VOLUME_OPEN_INTEREST_RATIO has data from \(HistoricalOptionsRequest.earliestDate), not \(date)")
      }
      queryItems.append(URLQueryItem(name: "date", value: date.rawValue))
    }
  }
}
