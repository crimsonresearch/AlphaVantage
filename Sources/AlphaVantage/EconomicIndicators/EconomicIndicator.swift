//
//  EconomicIndicator.swift
//

import Foundation

/// A US economic indicator that takes no parameters.
public enum EconomicIndicator: String, Codable, Hashable, CaseIterable, Sendable {
  /// Real GDP per capita, quarterly, in chained 2012 dollars.
  case realGDPPerCapita
  /// Annual inflation rate of consumer prices, in percent.
  case inflation
  /// Advance retail sales, monthly, in millions of dollars.
  case retailSales
  /// Manufacturers' new orders of durable goods, monthly, in millions of dollars.
  case durables
  /// Unemployment rate, monthly, in percent.
  case unemployment
  /// Total nonfarm payroll, monthly, in thousands of persons.
  case nonfarmPayroll

  /// The Alpha Vantage function for this indicator.
  public var function: Function {
    switch self {
    case .realGDPPerCapita: .realGDPPerCapita
    case .inflation: .inflation
    case .retailSales: .retailSales
    case .durables: .durables
    case .unemployment: .unemployment
    case .nonfarmPayroll: .nonfarmPayroll
    }
  }
}
