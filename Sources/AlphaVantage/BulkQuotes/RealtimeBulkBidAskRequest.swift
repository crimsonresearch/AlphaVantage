//
//  RealtimeBulkBidAskRequest.swift
//

import Foundation
import HTTPRequestable

/// `REALTIME_BULK_BID_ASK_PRICES`: top-of-book bid and ask for up to 100 US-traded symbols, including
/// extended hours. Premium.
@Endpoint(queryItems: ["function": Function.realtimeBulkBidAskPrices.rawValue])
public struct RealtimeBulkBidAskRequest: HTTPRequestConfigurable {
  public typealias ResultType = [RealtimeBidAsk]

  /// Most symbols Alpha Vantage accepts per request. It silently ignores any beyond this.
  public static let maximumSymbols = BulkSymbols.maximum

  /// Creates a bulk bid/ask request.
  ///
  /// - Parameter symbols: 1 to 100 US-traded symbols, for example `["MSFT", "AAPL", "IBM"]`.
  ///   Surrounding whitespace is trimmed.
  /// - Throws: `AlphaVantageError.invalid` if the list is empty, has more than 100 symbols, or contains
  ///   an empty symbol or one with a comma.
  public init(symbols: [String]) throws {
    try queryItems.append(URLQueryItem(name: "symbol", value: BulkSymbols.queryValue(symbols, for: .realtimeBulkBidAskPrices)))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(BulkDataResponse<RealtimeBidAsk>.self, from: data).data
    }
  }
}
