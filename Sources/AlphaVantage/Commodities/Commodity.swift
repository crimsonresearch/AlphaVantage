//
//  Commodity.swift
//

import Foundation

/// A metal or agricultural commodity with monthly prices, or the global index of all commodities.
public enum Commodity: String, Codable, Hashable, CaseIterable, Sendable {
  /// Copper, in dollars per metric ton.
  case copper
  /// Aluminum, in dollars per metric ton.
  case aluminum
  /// Wheat, in dollars per metric ton.
  case wheat
  /// Corn, in dollars per metric ton.
  case corn
  /// Cotton, in cents per pound.
  case cotton
  /// Sugar, in cents per pound.
  case sugar
  /// Coffee, in cents per pound.
  case coffee
  /// Global price index of all commodities (2016 = 100).
  case allCommodities

  /// The Alpha Vantage function for this commodity.
  public var function: Function {
    switch self {
    case .copper: .copper
    case .aluminum: .aluminum
    case .wheat: .wheat
    case .corn: .corn
    case .cotton: .cotton
    case .sugar: .sugar
    case .coffee: .coffee
    case .allCommodities: .allCommodities
    }
  }
}
