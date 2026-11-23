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

	static var dateFormatter: DateFormatter {
		let formatter = DateFormatter()
		formatter.dateFormat = "yyyy-mm-dd"
		return formatter
	}

	var dateFormatter: DateFormatter {
		Self.dateFormatter
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in
			let decoder = JSONDecoder()
			decoder.dateDecodingStrategy = .formatted(Self.dateFormatter)
			return try decoder.decode(GlobalQuoteResponse.self, from: data).globalQuote
		}
	}
}
