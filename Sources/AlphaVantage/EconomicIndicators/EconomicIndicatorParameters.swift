//
//  EconomicIndicatorParameters.swift
//

import Foundation

/// `quarterly` or `annual`, for `REAL_GDP`.
public enum RealGDPInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case quarterly
  case annual
}

/// `monthly` or `semiannual`, for `CPI`.
public enum CPIInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case monthly
  case semiannual
}

/// A US Treasury maturity, for `TREASURY_YIELD`.
public enum TreasuryMaturity: String, Codable, Hashable, CaseIterable, Sendable {
  case threeMonths = "3month"
  case twoYears = "2year"
  case fiveYears = "5year"
  case sevenYears = "7year"
  case tenYears = "10year"
  case thirtyYears = "30year"
}
