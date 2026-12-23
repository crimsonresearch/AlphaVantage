//
//  NewsSentimentRequest.swift
//

import Foundation
import HTTPRequestable

/// Order of `NEWS_SENTIMENT` results.
public enum NewsSort: String, Codable, Hashable, CaseIterable, Sendable {
  case latest = "LATEST"
  case earliest = "EARLIEST"
  case relevance = "RELEVANCE"
}

/// `NEWS_SENTIMENT`: live and historical market news with sentiment. Premium.
@Endpoint(queryItems: ["function": Function.newsSentiment.rawValue])
public struct NewsSentimentRequest: HTTPRequestConfigurable {
  public typealias ResultType = NewsSentiment

  /// Most articles one request can return.
  public static let maximumLimit = 1000

  /// Creates a news request. Optional parameters left `nil` are not sent.
  ///
  /// - Parameters:
  ///   - tickers: Only articles mentioning all of these, for example `["COIN", "CRYPTO:BTC", "FOREX:USD"]`.
  ///   - topics: Only articles covering all of these topics.
  ///   - timeFrom: Only articles published at or after this time. Sent in UTC to the minute.
  ///   - timeTo: Only articles published at or before this time. Without it, results run to now.
  ///   - sort: Result order. Alpha Vantage defaults to `.latest`.
  ///   - limit: Most articles to return, `1` to `1000`. Alpha Vantage defaults to `50`.
  /// - Throws: `AlphaVantageError.invalid` for an empty `tickers` or `topics` list, a blank ticker or one
  ///   containing a comma, `timeTo` before `timeFrom`, or `limit` outside `1...1000`.
  public init(tickers: [String]? = nil, topics: [NewsTopics]? = nil, timeFrom: Date? = nil, timeTo: Date? = nil,
              sort: NewsSort? = nil, limit: Int? = nil) throws
  {
    if let tickers {
      let trimmed = tickers.map { $0.trimmingCharacters(in: .whitespaces) }
      guard !trimmed.isEmpty else {
        throw AlphaVantageError.invalid("NEWS_SENTIMENT tickers must not be an empty list")
      }
      if let bad = trimmed.first(where: { $0.isEmpty || $0.contains(",") }) {
        throw AlphaVantageError.invalid("Invalid ticker \"\(bad)\"")
      }
      queryItems.append(URLQueryItem(name: "tickers", value: trimmed.joined(separator: ",")))
    }
    if let topics {
      guard !topics.isEmpty else {
        throw AlphaVantageError.invalid("NEWS_SENTIMENT topics must not be an empty list")
      }
      queryItems.append(URLQueryItem(name: "topics", value: topics.map(\.rawValue).joined(separator: ",")))
    }
    if let timeFrom, let timeTo, timeTo < timeFrom {
      throw AlphaVantageError.invalid("NEWS_SENTIMENT timeTo is before timeFrom")
    }
    if let timeFrom {
      queryItems.append(URLQueryItem(name: "time_from", value: NewsTime.string(from: timeFrom)))
    }
    if let timeTo {
      queryItems.append(URLQueryItem(name: "time_to", value: NewsTime.string(from: timeTo)))
    }
    if let sort {
      queryItems.append(URLQueryItem(name: "sort", value: sort.rawValue))
    }
    if let limit {
      guard (1 ... Self.maximumLimit).contains(limit) else {
        throw AlphaVantageError.invalid("NEWS_SENTIMENT limit must be 1 to \(Self.maximumLimit), got \(limit)")
      }
      queryItems.append(URLQueryItem(name: "limit", value: String(limit)))
    }
  }
}
