//
//  ReportTime.swift
//

import Foundation

/// When in the trading day a company reports earnings, from `EARNINGS` and `EARNINGS_CALENDAR`.
public enum ReportTime: String, Codable, Hashable, CaseIterable, Sendable {
  /// Before the market opens.
  case preMarket = "pre-market"
  /// After the market closes.
  case postMarket = "post-market"
}
