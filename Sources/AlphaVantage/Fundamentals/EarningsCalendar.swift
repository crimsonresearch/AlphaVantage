//
//  EarningsCalendar.swift
//

import Foundation

/// How far ahead `EARNINGS_CALENDAR` looks.
public enum EarningsCalendarHorizon: String, Codable, Hashable, CaseIterable, Sendable {
  case threeMonths = "3month"
  case sixMonths = "6month"
  case twelveMonths = "12month"
}

/// An upcoming earnings report, from `EARNINGS_CALENDAR`.
public struct UpcomingEarnings: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// Company name. `nil` when Alpha Vantage sends none.
  public let name: String?
  /// Expected report day.
  public let reportDate: MarketDay
  /// Last day of the fiscal period being reported.
  public let fiscalDateEnding: MarketDay
  /// Consensus EPS estimate, in ``currency``. `nil` when there is none, which is common for small companies.
  public let estimate: Decimal?
  /// Currency code of the estimate, for example `USD`.
  public let currency: String
  /// Before the market opens or after it closes. `nil` when not announced.
  public let reportTime: ReportTime?

  /// Creates an upcoming earnings report.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - name: Company name.
  ///   - reportDate: Expected report day.
  ///   - fiscalDateEnding: Last day of the fiscal period being reported.
  ///   - estimate: Consensus EPS estimate.
  ///   - currency: Currency code of the estimate.
  ///   - reportTime: Before the market opens or after it closes.
  public init(symbol: String, name: String?, reportDate: MarketDay, fiscalDateEnding: MarketDay, estimate: Decimal?,
              currency: String, reportTime: ReportTime?)
  {
    self.symbol = symbol
    self.name = name
    self.reportDate = reportDate
    self.fiscalDateEnding = fiscalDateEnding
    self.estimate = estimate
    self.currency = currency
    self.reportTime = reportTime
  }

  static let csvColumns = ["symbol", "name", "reportDate", "fiscalDateEnding", "estimate", "currency", "timeOfTheDay"]

  /// Reads an upcoming report from an `EARNINGS_CALENDAR` CSV row.
  ///
  /// - Throws: `DecodingError` if the symbol, either date or the currency is missing, or a value that is present
  ///   is malformed, including a time of day other than `pre-market` or `post-market`.
  init(row: CSVTable.Row) throws {
    self.symbol = try row.required("symbol") { $0 }
    self.name = try row.available("name")
    self.reportDate = try row.required("reportDate") { MarketDay($0) }
    self.fiscalDateEnding = try row.required("fiscalDateEnding") { MarketDay($0) }
    self.estimate = try row.available("estimate", NumberString.decimal)
    self.currency = try row.required("currency") { $0 }
    self.reportTime = try row.available("timeOfTheDay") { ReportTime(rawValue: $0) }
  }
}
