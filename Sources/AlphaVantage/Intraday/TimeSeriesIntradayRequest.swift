//
//  TimeSeriesIntradayRequest.swift
//
//  Created by Waqar Malik on 11/17/23.
//

import Foundation
import HTTPRequestable

@Endpoint(queryItems: ["function": Function.timeSeriesIntraday.rawValue])
public struct TimeSeriesIntradayRequest<T: Decodable>: HTTPRequestConfigurable {
	public typealias ResultType = T

	public init(symbol: String, interval: IntradayInterval) {
		let item = URLQueryItem(name: "symbol", value: symbol)
		queryItems.append(item)
		let intervalItem = URLQueryItem(name: "interval", value: interval.rawValue)
		queryItems.append(intervalItem)
	}

	static var dateFormatter: DateFormatter {
		let formatter = DateFormatter()
		formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
		return formatter
	}

	var dateFormatter: DateFormatter {
		Self.dateFormatter
	}

	public var responseDataTransformer: Transformer<Data, ResultType> {
		{ data in
			let decoder = JSONDecoder()
			decoder.dateDecodingStrategy = .formatted(Self.dateFormatter)
			return try decoder.decode(T.self, from: data)
		}
	}
}
