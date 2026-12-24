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
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .realtimeVolumeOpenInterestRatio)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
