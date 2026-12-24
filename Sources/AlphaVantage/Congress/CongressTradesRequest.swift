//
//  CongressTradesRequest.swift
//

import Foundation
import HTTPRequestable

/// `CONGRESS_TRADES`: latest and historical stock trades disclosed by US congressional representatives.
@Endpoint(queryItems: ["function": Function.congressTrades.rawValue])
public struct CongressTradesRequest: HTTPRequestConfigurable {
  public typealias ResultType = CongressTrades

  /// Creates a congress trades request for a stock, a politician, or both.
  ///
  /// - Parameters:
  ///   - symbol: Stock symbol, for example `AAPL`.
  ///   - bioguideID: Politician's Bioguide ID, for example `S000510`. See `POLITICIAN_METADATA`.
  /// - Throws: `AlphaVantageError.invalid` unless at least one of `symbol` and `bioguideID` is given and not blank.
  public init(symbol: String? = nil, bioguideID: String? = nil) throws {
    let symbol = symbol?.trimmingCharacters(in: .whitespaces)
    let bioguideID = bioguideID?.trimmingCharacters(in: .whitespaces)
    if symbol?.isEmpty == true || bioguideID?.isEmpty == true {
      throw AlphaVantageError.invalid("CONGRESS_TRADES symbol and bioguideID must not be blank")
    }
    guard symbol != nil || bioguideID != nil else {
      throw AlphaVantageError.invalid("CONGRESS_TRADES needs a symbol, a bioguideID, or both")
    }
    if let symbol {
      queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    }
    if let bioguideID {
      queryItems.append(URLQueryItem(name: "bioguide_id", value: bioguideID))
    }
  }
}
