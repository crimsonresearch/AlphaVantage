//
//  RealtimePutCallRatioRequest.swift
//

import Foundation
import HTTPRequestable

/// `REALTIME_PUT_CALL_RATIO`: realtime put-call ratios for a symbol's whole option chain and per expiration.
@Endpoint(queryItems: ["function": Function.realtimePutCallRatio.rawValue])
public struct RealtimePutCallRatioRequest: HTTPRequestConfigurable {
  public typealias ResultType = PutCallRatio

  /// Creates a realtime put-call ratio request.
  ///
  /// - Parameter symbol: Underlying equity, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .realtimePutCallRatio)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
