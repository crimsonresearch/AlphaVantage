//
//  HistoricalPutCallRatioRequest.swift
//

import Foundation
import HTTPRequestable

/// `HISTORICAL_PUT_CALL_RATIO`: put-call ratios for a symbol's whole option chain and per expiration, on one
/// trading day since 2008.
@Endpoint(queryItems: ["function": Function.historicalPutCallRatio.rawValue])
public struct HistoricalPutCallRatioRequest: HTTPRequestConfigurable {
  public typealias ResultType = PutCallRatio

  /// Creates a historical put-call ratio request.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day, from 2008-01-01. Left `nil`, it is not sent and Alpha Vantage returns the
  ///     previous trading session.
  /// - Throws: `AlphaVantageError.invalid` if `date` is before 2008-01-01.
  public init(symbol: String, date: MarketDay? = nil) throws {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let date {
      guard date >= HistoricalOptionsRequest.earliestDate else {
        throw AlphaVantageError.invalid("HISTORICAL_PUT_CALL_RATIO has data from \(HistoricalOptionsRequest.earliestDate), not \(date)")
      }
      queryItems.append(URLQueryItem(name: "date", value: date.rawValue))
    }
  }
}
