//
//  TimeSeriesDailyRequest.swift
//
//
//  Created by Waqar Malik on 11/18/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.timeSeriesDaily.rawValue])
public struct TimeSeriesDailyRequest: HTTPRequestConfigurable {
	public typealias ResultType = TimeSeriesDaily

	/// Creates a raw (as-traded) daily time series request.
	///
	/// - Parameters:
	///   - symbol: Equity symbol, for example `IBM`, `TSCO.LON` or `SHOP.TRT`.
	///   - outputSize: `.compact` (the default) returns the latest 100 data points. `.full` returns
	///     25+ years of history and requires a premium key. Left `nil`, it is not sent.
	public init(symbol: String, outputSize: OutputSize? = nil) {
		queryItems.append(URLQueryItem(name: "symbol", value: symbol))
		if let outputSize {
			queryItems.append(URLQueryItem(name: "outputsize", value: outputSize.rawValue))
		}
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
			return try decoder.decode(ResultType.self, from: data)
		}
	}
}
