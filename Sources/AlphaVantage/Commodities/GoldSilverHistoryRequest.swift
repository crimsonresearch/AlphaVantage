//
//  GoldSilverHistoryRequest.swift
//

import Foundation
import HTTPRequestable

/// `GOLD_SILVER_HISTORY`: daily, weekly or monthly gold or silver prices.
@Endpoint(queryItems: ["function": Function.goldSilverHistory.rawValue])
public struct GoldSilverHistoryRequest: HTTPRequestConfigurable {
  public typealias ResultType = PreciousMetalHistory

  /// Creates a price history request.
  ///
  /// - Parameters:
  ///   - metal: Gold or silver.
  ///   - interval: Time between prices.
  public init(metal: PreciousMetal, interval: DailySeriesInterval) {
    queryItems.append(URLQueryItem(name: "symbol", value: metal.rawValue))
    queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
  }
}
