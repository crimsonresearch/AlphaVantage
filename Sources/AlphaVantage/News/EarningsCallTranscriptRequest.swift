//
//  EarningsCallTranscriptRequest.swift
//

import Foundation
import HTTPRequestable

/// `EARNINGS_CALL_TRANSCRIPT`: a company's earnings call for one fiscal quarter, since 2010Q1, with
/// turn-by-turn sentiment.
@Endpoint(queryItems: ["function": Function.earningsCallTranscript.rawValue])
public struct EarningsCallTranscriptRequest: HTTPRequestConfigurable {
  public typealias ResultType = EarningsCallTranscript

  /// Earliest quarter Alpha Vantage has transcripts for.
  public static let earliestQuarter = FiscalQuarter(year: 2010, quarter: 1)!

  /// Creates an earnings call transcript request.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol, for example `IBM`.
  ///   - quarter: Fiscal quarter, from 2010Q1.
  /// - Throws: `AlphaVantageError.invalid` if `quarter` is before 2010Q1.
  public init(symbol: String, quarter: FiscalQuarter) throws {
    guard quarter >= Self.earliestQuarter else {
      throw AlphaVantageError.invalid("EARNINGS_CALL_TRANSCRIPT has transcripts from \(Self.earliestQuarter), not \(quarter)")
    }
    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
    queryItems.append(URLQueryItem(name: "quarter", value: quarter.rawValue))
  }
}
