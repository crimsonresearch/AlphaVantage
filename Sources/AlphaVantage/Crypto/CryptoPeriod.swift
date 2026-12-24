//
//  CryptoPeriod.swift
//

import Foundation

/// Which digital currency series to fetch, and its options.
public enum CryptoPeriod: Hashable, Sendable {
  /// `CRYPTO_INTRADAY` (premium). `outputSize` `.compact` is the latest 100 points.
  case intraday(IntradayInterval, outputSize: OutputSize? = nil)
  /// `DIGITAL_CURRENCY_DAILY`.
  case daily
  /// `DIGITAL_CURRENCY_WEEKLY`.
  case weekly
  /// `DIGITAL_CURRENCY_MONTHLY`.
  case monthly

  /// The Alpha Vantage function.
  public var function: Function {
    switch self {
    case .intraday: .cryptoIntraday
    case .daily: .digitalCurrencyDaily
    case .weekly: .digitalCurrencyWeekly
    case .monthly: .digitalCurrencyMonthly
    }
  }
}
