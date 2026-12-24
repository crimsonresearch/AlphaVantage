//
//  Entitlement.swift
//

import Foundation

/// Freshness of the data returned. When not set, Alpha Vantage returns historical data.
///
/// Both values require a premium plan.
public enum Entitlement: String, Hashable, CaseIterable, Sendable, Codable {
  /// Realtime data.
  case realtime
  /// Data delayed by 15 minutes.
  case delayed
}

extension Entitlement: CustomStringConvertible {
  public var description: String {
    rawValue
  }
}
