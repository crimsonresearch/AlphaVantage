//
//  IndexDataRequest.swift
//

import Foundation
import HTTPRequestable

/// `INDEX_DATA`: decades of daily, weekly or monthly OHLC history for a market index. Premium.
@Endpoint(queryItems: ["function": Function.indexData.rawValue])
public struct IndexDataRequest: HTTPRequestConfigurable {
  public typealias ResultType = IndexTimeSeries

  /// Creates an index data request.
  ///
  /// - Parameters:
  ///   - symbol: The index, for example `.dji` or `.spx`.
  ///   - interval: Time between data points.
  public init(symbol: MarketIndex, interval: IndexInterval) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol.rawValue))
    queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
  }
}
