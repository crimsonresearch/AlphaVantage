//
//  GlobalQuoteRequest.swift
//
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

@Endpoint(queryItems: ["function": Function.quote.rawValue])
public struct GlobalQuoteRequest: HTTPRequestConfigurable {
	public typealias ResultType = GlobalQuote

	public init(symbol: String) {
		let item = URLQueryItem(name: "symbol", value: symbol)
		queryItems.append(item)
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in
			try JSONDecoder().decode(GlobalQuoteResponse.self, from: data).globalQuote
		}
	}
}
