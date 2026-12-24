//
//  CommodityPriceRequest.swift
//

import Foundation
import HTTPRequestable

/// `COPPER`, `ALUMINUM`, `WHEAT`, `CORN`, `COTTON`, `SUGAR`, `COFFEE` or `ALL_COMMODITIES`: global commodity prices.
@Endpoint
public struct CommodityPriceRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates a commodity price request.
  ///
  /// - Parameters:
  ///   - commodity: The commodity.
  ///   - interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
  public init(commodity: Commodity, interval: MonthlySeriesInterval? = nil) {
    queryItems.append(URLQueryItem(name: "function", value: commodity.function.rawValue))
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
  }
}
