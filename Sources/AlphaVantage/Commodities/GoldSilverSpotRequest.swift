//
//  GoldSilverSpotRequest.swift
//

import Foundation
import HTTPRequestable

/// `GOLD_SILVER_SPOT`: the live spot price of gold or silver.
@Endpoint(queryItems: ["function": Function.goldSilverSpot.rawValue])
public struct GoldSilverSpotRequest: HTTPRequestConfigurable {
  public typealias ResultType = PreciousMetalSpotPrice

  /// Creates a spot price request.
  ///
  /// - Parameter metal: Gold or silver.
  public init(metal: PreciousMetal) {
    queryItems.append(URLQueryItem(name: "symbol", value: metal.rawValue))
  }
}
