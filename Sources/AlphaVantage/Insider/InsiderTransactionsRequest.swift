//
//  InsiderTransactionsRequest.swift
//

import Foundation
import HTTPRequestable

/// `INSIDER_TRANSACTIONS`: latest and historical insider transactions for a company, newest first.
@Endpoint(queryItems: ["function": Function.insiderTransactions.rawValue])
public struct InsiderTransactionsRequest: HTTPRequestConfigurable {
  public typealias ResultType = [InsiderTransaction]

  /// Creates an insider transactions request.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - from: Only transactions on or after this day. Left `nil`, it is not sent and all are returned.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String, from: MarketDay? = nil) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .insiderTransactions)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    if let from {
      queryItems.append(URLQueryItem(name: "from", value: from.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(BulkDataResponse<InsiderTransaction>.self, from: data).data
    }
  }
}
