//
//  IndexCatalogRequest.swift
//

import Foundation
import HTTPRequestable

/// `INDEX_CATALOG`: every index symbol `INDEX_DATA` supports, with its long-form name.
///
/// Decoding throws `AlphaVantageError.errorMessage` or `.information` with Alpha Vantage's message for an
/// error or rate-limit notice (`Error Message`, `Information` or `Note`).
@Endpoint(queryItems: ["function": Function.indexCatalog.rawValue])
public struct IndexCatalogRequest: HTTPRequestConfigurable {
  /// Index symbol to long-form name, for example `.dji` → `"Dow Jones Industrial Average"`.
  ///
  /// Names are exactly as Alpha Vantage sends them, which for a few includes stray spaces. The response
  /// is a JSON object, so no order is implied.
  public typealias ResultType = [MarketIndex: String]

  /// Creates an index catalog request.
  public init() {}

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      // A notice is also a string-to-string object, so it would otherwise decode as a one-entry catalog.
      // The client's notice interceptor catches it first; this covers using the transformer directly.
      if let notice = AlphaVantageNotice.error(in: data) {
        throw notice
      }
      let catalog = try JSONDecoder().decode([String: String].self, from: data)
      if let empty = catalog.keys.first(where: { $0.trimmingCharacters(in: .whitespaces).isEmpty }) {
        throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Empty index symbol \"\(empty)\""))
      }
      return Dictionary(uniqueKeysWithValues: catalog.map { (MarketIndex($0.key), $0.value) })
    }
  }
}
