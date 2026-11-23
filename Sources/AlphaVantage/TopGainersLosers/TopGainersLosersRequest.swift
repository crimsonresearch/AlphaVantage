//
//  TopGainersLosersRequest.swift
//
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.topGainersLosers.rawValue])
public struct TopGainersLosersRequest: HTTPRequestConfigurable {
	public typealias ResultType = TopGainersLosers

	public init() {}
}
