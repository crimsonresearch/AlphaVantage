//
//  HTTPRequestable+AlphaVantage.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

public extension HTTPRequestConfigurable {
  /// The Alpha Vantage query endpoint, `https://www.alphavantage.co/query`.
  var environment: HTTPEnvironment { .init(authority: "www.alphavantage.co", scheme: "https", path: "/query") }
}

// HTTPRequestable 0.80 provides the default `responseDataTransformer` for `Decodable`
// result types, so no JSON-decoding default is declared here.
