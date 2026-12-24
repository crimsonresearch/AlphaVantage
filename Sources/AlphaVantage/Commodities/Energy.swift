//
//  Energy.swift
//

import Foundation

/// An energy commodity with daily prices: `WTI`, `BRENT` or `NATURAL_GAS`.
public enum Energy: String, Codable, Hashable, CaseIterable, Sendable {
  /// West Texas Intermediate crude oil, in dollars per barrel.
  case wti
  /// Brent crude oil, in dollars per barrel.
  case brent
  /// Henry Hub natural gas spot price, in dollars per million BTU.
  case naturalGas

  /// The Alpha Vantage function for this commodity.
  public var function: Function {
    switch self {
    case .wti: .wti
    case .brent: .brent
    case .naturalGas: .naturalGas
    }
  }
}
