//
//  TimeSeriesMonthlyRequest.swift
//
//  Created by Waqar Malik on 11/18/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.timeSeriesMonthly.rawValue])
public struct TimeSeriesMonthlyRequest: HTTPRequestConfigurable {
  public typealias ResultType = StockTimeSeries

  public init(symbol: String) {
    let item = URLQueryItem(name: "symbol", value: symbol)
    queryItems.append(item)
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try StockTimeSeries.decode(from: data, seriesKey: "Monthly Time Series") }
  }
}
