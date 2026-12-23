//
//  HistoricalOptionsRequest.swift
//

import Foundation
import HTTPRequestable

/// `HISTORICAL_OPTIONS`: the full options chain for a symbol on one trading day, since 2008, with implied
/// volatility and greeks. Sorted by expiration and then strike. Premium.
@Endpoint(queryItems: ["function": Function.historicalOptions.rawValue])
public struct HistoricalOptionsRequest: HTTPRequestConfigurable {
  public typealias ResultType = [OptionContract]

  /// Earliest trading day Alpha Vantage has historical options for.
  public static let earliestDate = MarketDay(year: 2008, month: 1, day: 1)!

  /// Creates a historical options request. Optional parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - symbol: Underlying equity, for example `IBM`.
  ///   - date: Trading day to fetch, from 2008-01-01. Alpha Vantage defaults to the previous trading session.
  ///   - contract: One OCC contract ID, for example `IBM270115C00390000`, instead of the whole chain.
  ///   - expiration: Only contracts expiring on this day.
  /// - Throws: `AlphaVantageError.invalid` if `date` is before 2008-01-01 or `contract` is empty or whitespace.
  public init(symbol: String, date: MarketDay? = nil, contract: String? = nil, expiration: MarketDay? = nil) throws {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let date {
      guard date >= Self.earliestDate else {
        throw AlphaVantageError.invalid("HISTORICAL_OPTIONS has data from \(Self.earliestDate), not \(date)")
      }
      queryItems.append(URLQueryItem(name: "date", value: date.rawValue))
    }
    if let contract {
      let trimmed = contract.trimmingCharacters(in: .whitespaces)
      guard !trimmed.isEmpty else {
        throw AlphaVantageError.invalid("HISTORICAL_OPTIONS contract must not be empty")
      }
      queryItems.append(URLQueryItem(name: "contract", value: trimmed))
    }
    if let expiration {
      queryItems.append(URLQueryItem(name: "expiration", value: expiration.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(BulkDataResponse<OptionContract>.self, from: data).data
    }
  }
}
