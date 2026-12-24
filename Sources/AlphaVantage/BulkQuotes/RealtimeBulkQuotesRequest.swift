//
//  RealtimeBulkQuotesRequest.swift
//

import Foundation
import HTTPRequestable

/// `REALTIME_BULK_QUOTES`: realtime quotes for up to 100 US-traded symbols, including extended hours. Premium.
@Endpoint(queryItems: ["function": Function.realtimeBulkQuotes.rawValue])
public struct RealtimeBulkQuotesRequest: HTTPRequestConfigurable {
  public typealias ResultType = [RealtimeBulkQuote]

  /// Most symbols Alpha Vantage accepts per request. It silently ignores any beyond this.
  public static let maximumSymbols = BulkSymbols.maximum

  /// Creates a bulk quotes request.
  ///
  /// - Parameter symbols: 1 to 100 US-traded symbols, for example `["MSFT", "AAPL", "IBM"]`.
  ///   Surrounding whitespace is trimmed.
  /// - Throws: `AlphaVantageError.invalid` if the list is empty, has more than 100 symbols, or contains
  ///   an empty symbol or one with a comma. Alpha Vantage would silently drop symbols past the 100th,
  ///   so the request is refused instead.
  public init(symbols: [String]) throws {
    try queryItems.append(URLQueryItem(name: "symbol", value: BulkSymbols.queryValue(symbols, for: .realtimeBulkQuotes)))
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try JSONDecoder().decode(BulkDataResponse<RealtimeBulkQuote>.self, from: data).data
    }
  }
}
