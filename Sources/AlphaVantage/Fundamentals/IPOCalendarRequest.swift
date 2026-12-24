//
//  IPOCalendarRequest.swift
//

import Foundation
import HTTPRequestable

/// `IPO_CALENDAR`: initial public offerings expected in the next three months.
///
/// Alpha Vantage answers in CSV only; the response is parsed into ``UpcomingIPO`` values.
@Endpoint(queryItems: ["function": Function.ipoCalendar.rawValue])
public struct IPOCalendarRequest: HTTPRequestConfigurable {
  public typealias ResultType = [UpcomingIPO]

  /// Creates an IPO calendar request.
  public init() {}

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in
      try CSVTable(data: data, requiredColumns: UpcomingIPO.csvColumns).rows.map(UpcomingIPO.init(row:))
    }
  }
}
