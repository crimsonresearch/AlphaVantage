//
//  SymbolSearchRequest.swift
//
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.search.rawValue])
public struct SymbolSearchRequest: HTTPRequestConfigurable {
  public typealias ResultType = [SearchSymbol]

  /// Creates the request.
  ///
  /// - Throws: `AlphaVantageError.invalid` if `query` is empty or only whitespace.
  public init(query: String) throws {
    let query = try RequestValidation.required(query, "query", for: .search)

    let item = URLQueryItem(name: "keywords", value: query)
    queryItems.append(item)
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(SymbolSearchResponse.self, from: data).bestMatches
    }
  }
}
