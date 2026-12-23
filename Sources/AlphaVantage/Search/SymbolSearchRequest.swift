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

  public init(query: String) {
    let item = URLQueryItem(name: "keywords", value: query)
    queryItems.append(item)
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(SymbolSearchResponse.self, from: data).bestMatches
    }
  }
}
