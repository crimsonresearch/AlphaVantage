//
//  EarningsEstimates.swift
//

import Foundation

/// Analysts' annual and quarterly earnings per share and revenue estimates for a company, from `EARNINGS_ESTIMATES`.
public struct EarningsEstimates: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// One estimate per fiscal year or quarter, in the order sent: latest period first.
  public let estimates: [EarningsEstimate]

  /// Creates an estimate history.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - estimates: One estimate per fiscal period.
  public init(symbol: String, estimates: [EarningsEstimate]) {
    self.symbol = symbol
    self.estimates = estimates
  }
}

/// Consensus earnings per share and revenue estimates for one fiscal year or quarter.
///
/// Amounts are `Decimal`; analyst and revision counts are whole numbers. A value is `nil` when Alpha Vantage has
/// none, which it sends as `null`.
public struct EarningsEstimate: Codable, Hashable, Sendable {
  /// The length of the period an estimate covers.
  public enum Horizon: String, Codable, Hashable, CaseIterable, Sendable {
    case fiscalYear = "fiscal year"
    case fiscalQuarter = "fiscal quarter"
  }

  /// Last day of the fiscal period.
  public let date: MarketDay
  /// Whether this estimates a fiscal year or a fiscal quarter.
  public let horizon: Horizon

  /// Average EPS estimate.
  public let epsAverage: Decimal?
  /// Highest EPS estimate.
  public let epsHigh: Decimal?
  /// Lowest EPS estimate.
  public let epsLow: Decimal?
  /// Number of analysts estimating EPS.
  public let epsAnalystCount: Int?
  /// Average EPS estimate 7 days ago.
  public let epsAverage7DaysAgo: Decimal?
  /// Average EPS estimate 30 days ago.
  public let epsAverage30DaysAgo: Decimal?
  /// Average EPS estimate 60 days ago.
  public let epsAverage60DaysAgo: Decimal?
  /// Average EPS estimate 90 days ago.
  public let epsAverage90DaysAgo: Decimal?
  /// Upward EPS estimate revisions in the last 7 days.
  public let epsRevisionsUpLast7Days: Int?
  /// Downward EPS estimate revisions in the last 7 days.
  public let epsRevisionsDownLast7Days: Int?
  /// Upward EPS estimate revisions in the last 30 days.
  public let epsRevisionsUpLast30Days: Int?
  /// Downward EPS estimate revisions in the last 30 days.
  public let epsRevisionsDownLast30Days: Int?

  /// Average revenue estimate.
  public let revenueAverage: Decimal?
  /// Highest revenue estimate.
  public let revenueHigh: Decimal?
  /// Lowest revenue estimate.
  public let revenueLow: Decimal?
  /// Number of analysts estimating revenue.
  public let revenueAnalystCount: Int?

  /// Creates an estimate.
  ///
  /// - Parameters:
  ///   - date: Last day of the fiscal period.
  ///   - horizon: Fiscal year or fiscal quarter.
  ///   - epsAverage: Average EPS estimate.
  ///   - epsHigh: Highest EPS estimate.
  ///   - epsLow: Lowest EPS estimate.
  ///   - epsAnalystCount: Number of analysts estimating EPS.
  ///   - epsAverage7DaysAgo: Average EPS estimate 7 days ago.
  ///   - epsAverage30DaysAgo: Average EPS estimate 30 days ago.
  ///   - epsAverage60DaysAgo: Average EPS estimate 60 days ago.
  ///   - epsAverage90DaysAgo: Average EPS estimate 90 days ago.
  ///   - epsRevisionsUpLast7Days: Upward revisions in the last 7 days.
  ///   - epsRevisionsDownLast7Days: Downward revisions in the last 7 days.
  ///   - epsRevisionsUpLast30Days: Upward revisions in the last 30 days.
  ///   - epsRevisionsDownLast30Days: Downward revisions in the last 30 days.
  ///   - revenueAverage: Average revenue estimate.
  ///   - revenueHigh: Highest revenue estimate.
  ///   - revenueLow: Lowest revenue estimate.
  ///   - revenueAnalystCount: Number of analysts estimating revenue.
  public init(date: MarketDay, horizon: Horizon, epsAverage: Decimal?, epsHigh: Decimal?, epsLow: Decimal?,
              epsAnalystCount: Int?, epsAverage7DaysAgo: Decimal?, epsAverage30DaysAgo: Decimal?,
              epsAverage60DaysAgo: Decimal?, epsAverage90DaysAgo: Decimal?, epsRevisionsUpLast7Days: Int?,
              epsRevisionsDownLast7Days: Int?, epsRevisionsUpLast30Days: Int?, epsRevisionsDownLast30Days: Int?,
              revenueAverage: Decimal?, revenueHigh: Decimal?, revenueLow: Decimal?, revenueAnalystCount: Int?)
  {
    self.date = date
    self.horizon = horizon
    self.epsAverage = epsAverage
    self.epsHigh = epsHigh
    self.epsLow = epsLow
    self.epsAnalystCount = epsAnalystCount
    self.epsAverage7DaysAgo = epsAverage7DaysAgo
    self.epsAverage30DaysAgo = epsAverage30DaysAgo
    self.epsAverage60DaysAgo = epsAverage60DaysAgo
    self.epsAverage90DaysAgo = epsAverage90DaysAgo
    self.epsRevisionsUpLast7Days = epsRevisionsUpLast7Days
    self.epsRevisionsDownLast7Days = epsRevisionsDownLast7Days
    self.epsRevisionsUpLast30Days = epsRevisionsUpLast30Days
    self.epsRevisionsDownLast30Days = epsRevisionsDownLast30Days
    self.revenueAverage = revenueAverage
    self.revenueHigh = revenueHigh
    self.revenueLow = revenueLow
    self.revenueAnalystCount = revenueAnalystCount
  }

  /// Decodes an estimate; numbers arrive as strings, counts with a zero fraction (`"25.0000"`).
  ///
  /// - Throws: `DecodingError` if the date or horizon is missing or unknown, or a value that is present is
  ///   malformed, including a count with a non-zero fraction or below zero.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.date = try container.decode(MarketDay.self, forKey: .date)
    self.horizon = try container.decode(Horizon.self, forKey: .horizon)
    self.epsAverage = try container.decodeAvailable(forKey: .epsAverage, NumberString.decimal)
    self.epsHigh = try container.decodeAvailable(forKey: .epsHigh, NumberString.decimal)
    self.epsLow = try container.decodeAvailable(forKey: .epsLow, NumberString.decimal)
    self.epsAnalystCount = try container.decodeAvailable(forKey: .epsAnalystCount, NumberString.count)
    self.epsAverage7DaysAgo = try container.decodeAvailable(forKey: .epsAverage7DaysAgo, NumberString.decimal)
    self.epsAverage30DaysAgo = try container.decodeAvailable(forKey: .epsAverage30DaysAgo, NumberString.decimal)
    self.epsAverage60DaysAgo = try container.decodeAvailable(forKey: .epsAverage60DaysAgo, NumberString.decimal)
    self.epsAverage90DaysAgo = try container.decodeAvailable(forKey: .epsAverage90DaysAgo, NumberString.decimal)
    self.epsRevisionsUpLast7Days = try container.decodeAvailable(forKey: .epsRevisionsUpLast7Days, NumberString.count)
    self.epsRevisionsDownLast7Days = try container.decodeAvailable(forKey: .epsRevisionsDownLast7Days, NumberString.count)
    self.epsRevisionsUpLast30Days = try container.decodeAvailable(forKey: .epsRevisionsUpLast30Days, NumberString.count)
    self.epsRevisionsDownLast30Days = try container.decodeAvailable(forKey: .epsRevisionsDownLast30Days, NumberString.count)
    self.revenueAverage = try container.decodeAvailable(forKey: .revenueAverage, NumberString.decimal)
    self.revenueHigh = try container.decodeAvailable(forKey: .revenueHigh, NumberString.decimal)
    self.revenueLow = try container.decodeAvailable(forKey: .revenueLow, NumberString.decimal)
    self.revenueAnalystCount = try container.decodeAvailable(forKey: .revenueAnalystCount, NumberString.count)
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `null` for a missing value.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(date, forKey: .date)
    try container.encode(horizon, forKey: .horizon)
    try container.encode(epsAverage?.description, forKey: .epsAverage)
    try container.encode(epsHigh?.description, forKey: .epsHigh)
    try container.encode(epsLow?.description, forKey: .epsLow)
    try container.encode(epsAnalystCount?.description, forKey: .epsAnalystCount)
    try container.encode(epsAverage7DaysAgo?.description, forKey: .epsAverage7DaysAgo)
    try container.encode(epsAverage30DaysAgo?.description, forKey: .epsAverage30DaysAgo)
    try container.encode(epsAverage60DaysAgo?.description, forKey: .epsAverage60DaysAgo)
    try container.encode(epsAverage90DaysAgo?.description, forKey: .epsAverage90DaysAgo)
    try container.encode(epsRevisionsUpLast7Days?.description, forKey: .epsRevisionsUpLast7Days)
    try container.encode(epsRevisionsDownLast7Days?.description, forKey: .epsRevisionsDownLast7Days)
    try container.encode(epsRevisionsUpLast30Days?.description, forKey: .epsRevisionsUpLast30Days)
    try container.encode(epsRevisionsDownLast30Days?.description, forKey: .epsRevisionsDownLast30Days)
    try container.encode(revenueAverage?.description, forKey: .revenueAverage)
    try container.encode(revenueHigh?.description, forKey: .revenueHigh)
    try container.encode(revenueLow?.description, forKey: .revenueLow)
    try container.encode(revenueAnalystCount?.description, forKey: .revenueAnalystCount)
  }

  private enum CodingKeys: String, CodingKey {
    case date
    case horizon
    case epsAverage = "eps_estimate_average"
    case epsHigh = "eps_estimate_high"
    case epsLow = "eps_estimate_low"
    case epsAnalystCount = "eps_estimate_analyst_count"
    case epsAverage7DaysAgo = "eps_estimate_average_7_days_ago"
    case epsAverage30DaysAgo = "eps_estimate_average_30_days_ago"
    case epsAverage60DaysAgo = "eps_estimate_average_60_days_ago"
    case epsAverage90DaysAgo = "eps_estimate_average_90_days_ago"
    case epsRevisionsUpLast7Days = "eps_estimate_revision_up_trailing_7_days"
    case epsRevisionsDownLast7Days = "eps_estimate_revision_down_trailing_7_days"
    case epsRevisionsUpLast30Days = "eps_estimate_revision_up_trailing_30_days"
    case epsRevisionsDownLast30Days = "eps_estimate_revision_down_trailing_30_days"
    case revenueAverage = "revenue_estimate_average"
    case revenueHigh = "revenue_estimate_high"
    case revenueLow = "revenue_estimate_low"
    case revenueAnalystCount = "revenue_estimate_analyst_count"
  }
}
