//
//  ListingStatusRequest.swift
//

import Foundation
import HTTPRequestable

/// `LISTING_STATUS`: active or delisted US stocks and ETFs, on the latest trading day or a day in history.
///
/// Alpha Vantage answers in CSV only; the response is parsed into ``ListedSecurity`` values.
@Endpoint(queryItems: ["function": Function.listingStatus.rawValue])
public struct ListingStatusRequest: HTTPRequestConfigurable {
  public typealias ResultType = [ListedSecurity]

  /// Earliest day Alpha Vantage has listing history for. Its documentation asks for a date later than 2010-01-01.
  public static let earliestDate = MarketDay(year: 2010, month: 1, day: 2)!

  /// Creates a listing status request. Parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - date: Day to report listings for, from 2010-01-02. Alpha Vantage defaults to the latest trading day.
  ///   - state: `.active` or `.delisted` securities. Alpha Vantage defaults to `.active`.
  /// - Throws: `AlphaVantageError.invalid` if `date` is before 2010-01-02.
  public init(date: MarketDay? = nil, state: ListingState? = nil) throws {
    if let date {
      guard date >= Self.earliestDate else {
        throw AlphaVantageError.invalid("LISTING_STATUS has data from \(Self.earliestDate), not \(date)")
      }
      queryItems.append(URLQueryItem(name: "date", value: date.rawValue))
    }
    if let state {
      queryItems.append(URLQueryItem(name: "state", value: state.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try CSVTable(data: data, requiredColumns: ListedSecurity.csvColumns).rows.map(ListedSecurity.init(row:))
    }
  }
}
