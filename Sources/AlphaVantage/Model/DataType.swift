//
//  DataType.swift
//
//  Created by Waqar Malik on 11/16/23.
//

import Foundation

/// Alpha Vantage's `datatype` parameter.
///
/// No request takes it: JSON endpoints decode into typed models, and the CSV-only endpoints are parsed as CSV.
@available(*, deprecated, message: "No request takes a data type; this will be removed in the next major version.")
public enum DataType: String, Hashable, CaseIterable, Sendable, Codable, CustomStringConvertible, CustomDebugStringConvertible {
  case json
  case csv

  public var description: String {
    rawValue
  }

  public var debugDescription: String {
    rawValue
  }
}
