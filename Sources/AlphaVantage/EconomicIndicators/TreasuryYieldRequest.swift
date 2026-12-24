//
//  TreasuryYieldRequest.swift
//

import Foundation
import HTTPRequestable

/// `TREASURY_YIELD`: the US Treasury yield for one maturity, in percent.
@Endpoint(queryItems: ["function": Function.treasuryYield.rawValue])
public struct TreasuryYieldRequest: HTTPRequestConfigurable {
  public typealias ResultType = EconomicSeries

  /// Creates a Treasury yield request. Parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - interval: Time between data points. Alpha Vantage defaults to `.monthly`.
  ///   - maturity: The maturity. Alpha Vantage defaults to `.tenYears`.
  public init(interval: DailySeriesInterval? = nil, maturity: TreasuryMaturity? = nil) {
    if let interval {
      queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
    }
    if let maturity {
      queryItems.append(URLQueryItem(name: "maturity", value: maturity.rawValue))
    }
  }
}
