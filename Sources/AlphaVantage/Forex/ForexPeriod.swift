//
//  ForexPeriod.swift
//

import Foundation

/// Which forex series to fetch, and its options.
public enum ForexPeriod: Hashable, Sendable {
  /// `FX_INTRADAY` (premium). `outputSize` `.compact` is the latest 100 points.
  case intraday(IntradayInterval, outputSize: OutputSize? = nil)
  /// `FX_DAILY`. `outputSize` `.compact` is the latest 100 points.
  case daily(outputSize: OutputSize? = nil)
  /// `FX_WEEKLY`.
  case weekly
  /// `FX_MONTHLY`.
  case monthly

  /// The Alpha Vantage function.
  public var function: Function {
    switch self {
    case .intraday: .fxIntraday
    case .daily: .fxDaily
    case .weekly: .fxWeekly
    case .monthly: .fxMonthly
    }
  }
}
