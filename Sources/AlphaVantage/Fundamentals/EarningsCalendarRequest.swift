//
//  EarningsCalendarRequest.swift
//

import Foundation
import HTTPRequestable

/// `EARNINGS_CALENDAR`: companies expected to report earnings in the next 3, 6 or 12 months.
///
/// Alpha Vantage answers in CSV only; the response is parsed into ``UpcomingEarnings`` values.
@Endpoint(queryItems: ["function": Function.earningsCalendar.rawValue])
public struct EarningsCalendarRequest: HTTPRequestConfigurable {
  public typealias ResultType = [UpcomingEarnings]

  /// Creates an earnings calendar request. Parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - symbol: Only this company, for example `IBM`. Alpha Vantage defaults to every company.
  ///   - horizon: How far ahead to look. Alpha Vantage defaults to `.threeMonths`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String? = nil, horizon: EarningsCalendarHorizon? = nil) throws {
    let symbol = try symbol.map { try RequestValidation.required($0, "symbol", for: .earningsCalendar) }

    if let symbol {
      queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    }
    if let horizon {
      queryItems.append(URLQueryItem(name: "horizon", value: horizon.rawValue))
    }
  }

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try CSVTable(data: data, requiredColumns: UpcomingEarnings.csvColumns).rows.map(UpcomingEarnings.init(row:))
    }
  }
}
