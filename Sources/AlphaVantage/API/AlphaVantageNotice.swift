//
//  AlphaVantageNotice.swift
//
//  Alpha Vantage reports errors, rate limits and premium-only notices with HTTP 200 and a small JSON
//  object such as `{"Information": "..."}`. These turn that into an `AlphaVantageError` carrying the message.
//

import Foundation
import HTTPRequestable
import HTTPTypes

enum AlphaVantageNotice {
  /// Notice bodies are a sentence or two; larger bodies are real data and aren't parsed a second time.
  static let maximumNoticeSize = 4096

  /// Returns the error a notice body represents, or `nil` for anything else.
  ///
  /// A body is a notice only if it is a JSON object whose keys are all notice keys (`Error Message`,
  /// `Information`, `Note`) with string values, or only `error` and `trace` (the analytics endpoints' format),
  /// so data that merely contains one of those keys is unaffected.
  static func error(in data: Data) -> AlphaVantageError? {
    guard data.count <= maximumNoticeSize,
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          !object.isEmpty
    else {
      return nil
    }
    // The analytics endpoints report errors as {"error": "...", "trace": "<server traceback>"}. The trace is
    // internal detail, so only the message is kept.
    if let message = object["error"] as? String, Set(object.keys).isSubset(of: ["error", "trace"]) {
      return .errorMessage(message)
    }
    var messages: [String: String] = [:]
    for (key, value) in object {
      guard ["Error Message", "Information", "Note"].contains(key), let message = value as? String else {
        return nil
      }
      messages[key] = message
    }
    if let message = messages["Error Message"] {
      return .errorMessage(message)
    }
    if let message = messages["Note"] ?? messages["Information"] {
      return .information(message)
    }
    return nil
  }
}

/// Throws ``AlphaVantageError/errorMessage(_:)`` or ``AlphaVantageError/information(_:)`` when Alpha Vantage
/// answers with an error, rate-limit or premium notice instead of data.
///
/// ``AlphaVantage`` installs this first, ahead of any interceptors passed to its initializer.
public struct AlphaVantageNoticeInterceptor: HTTPInterceptor {
  /// Creates the interceptor.
  public init() {}

  /// Forwards the request, then checks the response body for an Alpha Vantage notice.
  ///
  /// - Parameters:
  ///   - request: The outgoing request.
  ///   - next: The rest of the interceptor chain.
  ///   - delegate: Task-specific delegate.
  /// - Returns: The response, unchanged, when it is not a notice.
  /// - Throws: `AlphaVantageError.errorMessage` or `.information` for a notice, or any error from `next`.
  public func intercept(_ request: HTTPRequest, next: @escaping NextHandler,
                        delegate: (any URLSessionTaskDelegate)?) async throws -> HTTPClientResponse
  {
    let response = try await next(request, delegate)
    if case .data(let data) = response.responseBody, let error = AlphaVantageNotice.error(in: data) {
      throw error
    }
    return response
  }
}
