//
//  PreciousMetal.swift
//

import Foundation

/// Gold or silver, for `GOLD_SILVER_SPOT` and `GOLD_SILVER_HISTORY`.
public enum PreciousMetal: String, Codable, Hashable, CaseIterable, Sendable {
  /// Gold (`XAU`).
  case gold = "GOLD"
  /// Silver (`XAG`).
  case silver = "SILVER"
}
