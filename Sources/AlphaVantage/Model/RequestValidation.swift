//
//  RequestValidation.swift
//

import Foundation

/// Checks request parameters before anything is sent.
enum RequestValidation {
  /// Returns `value` without surrounding whitespace.
  ///
  /// - Parameters:
  ///   - value: The parameter's value.
  ///   - name: The parameter's name, for the error message.
  ///   - function: The request's function, for the error message.
  /// - Throws: `AlphaVantageError.invalid` if nothing is left.
  static func required(_ value: String, _ name: String, for function: Function) throws -> String {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else {
      throw AlphaVantageError.invalid("\(function.rawValue) \(name) must not be empty")
    }
    return trimmed
  }
}
