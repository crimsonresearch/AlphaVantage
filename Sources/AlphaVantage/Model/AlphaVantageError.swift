//
//  AlphaVantageError.swift
//
//
//  Created by Waqar Malik on 5/12/24.
//

import Foundation

/// Errors the library throws, besides `DecodingError` for malformed responses and `URLError` for network failures.
public enum AlphaVantageError: LocalizedError {
  /// A request parameter is invalid, for example an empty symbol; nothing was sent.
  case invalid(String)
  /// Alpha Vantage rejected the request (`Error Message`), for example an unknown symbol or function.
  case errorMessage(String)
  /// Alpha Vantage answered with a notice instead of data (`Information` or `Note`), for example a rate
  /// limit or a premium-only endpoint.
  case information(String)

  public var errorDescription: String? {
    switch self {
    case .invalid(let message):
      String(localized: "invalid", bundle: .module) + ": \(message)"
    case .errorMessage(let message):
      String(localized: "error_message", bundle: .module) + ": \(message)"
    case .information(let message):
      String(localized: "information", bundle: .module) + ": \(message)"
    }
  }
}
