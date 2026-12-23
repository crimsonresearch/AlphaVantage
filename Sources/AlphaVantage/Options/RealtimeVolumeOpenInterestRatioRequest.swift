//
//  RealtimeVolumeOpenInterestRatioRequest.swift
//

import Foundation
import HTTPRequestable

/// `REALTIME_VOLUME_OPEN_INTEREST_RATIO`: realtime volume-to-open-interest ratio for every contract in a
/// symbol's option chain.
@Endpoint(queryItems: ["function": Function.realtimeVolumeOpenInterestRatio.rawValue])
public struct RealtimeVolumeOpenInterestRatioRequest: HTTPRequestConfigurable {
  public typealias ResultType = VolumeOpenInterestRatio

  /// Creates a realtime volume-to-open-interest ratio request.
  ///
  /// - Parameter symbol: Underlying equity, for example `NVDA`.
  public init(symbol: String) {
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
