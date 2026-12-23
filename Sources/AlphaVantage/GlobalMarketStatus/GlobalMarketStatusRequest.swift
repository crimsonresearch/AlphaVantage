//
//  GlobalMarketStatusRequest.swift
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation
import HTTPRequestable
import HTTPTypes

@Endpoint(queryItems: ["function": Function.marketStatus.rawValue])
public struct GlobalMarketStatusRequest: HTTPRequestConfigurable {
  public typealias ResultType = GlobalMarketStatus

  public init() {}
}
