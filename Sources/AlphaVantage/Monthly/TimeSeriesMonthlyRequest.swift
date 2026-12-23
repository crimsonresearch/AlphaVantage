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
  public typealias ResultType = TimeSeriesMonthly

  public init(symbol: String) {
    let item = URLQueryItem(name: "symbol", value: symbol)
    queryItems.append(item)
  }
}
