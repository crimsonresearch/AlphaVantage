//
//  EarningsCallTranscript.swift
//

import Foundation

/// An earnings call transcript with turn-by-turn sentiment, from `EARNINGS_CALL_TRANSCRIPT`.
public struct EarningsCallTranscript: Codable, Hashable, Sendable {
  /// One speaker's turn in the call.
  public struct Turn: Codable, Hashable, Sendable {
    /// Speaker's name, or `Operator`.
    public let speaker: String
    /// Speaker's role, for example `CEO`, `CFO`, `Analyst` or `Operator`.
    public let title: String
    /// What was said.
    public let content: String
    /// Sentiment of the turn. A score, so `Double`.
    public let sentiment: Double

    /// Creates a turn.
    ///
    /// - Parameters:
    ///   - speaker: Speaker's name.
    ///   - title: Speaker's role.
    ///   - content: What was said.
    ///   - sentiment: Sentiment score.
    public init(speaker: String, title: String, content: String, sentiment: Double) {
      self.speaker = speaker
      self.title = title
      self.content = content
      self.sentiment = sentiment
    }

    /// Decodes a turn; `sentiment` arrives as a string.
    ///
    /// - Throws: `DecodingError` if a field is missing or `sentiment` is not a number.
    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.speaker = try container.decode(String.self, forKey: .speaker)
      self.title = try container.decode(String.self, forKey: .title)
      self.content = try container.decode(String.self, forKey: .content)
      self.sentiment = try container.decodeDoubleString(forKey: .sentiment)
    }

    /// Encodes in Alpha Vantage's shape, with `sentiment` as a string.
    public func encode(to encoder: any Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(speaker, forKey: .speaker)
      try container.encode(title, forKey: .title)
      try container.encode(content, forKey: .content)
      try container.encode(String(sentiment), forKey: .sentiment)
    }

    private enum CodingKeys: String, CodingKey {
      case speaker
      case title
      case content
      case sentiment
    }
  }

  /// Company symbol.
  public let symbol: String
  /// Fiscal quarter of the call.
  public let quarter: FiscalQuarter
  /// The call, in order.
  public let turns: [Turn]

  /// Creates a transcript.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - quarter: Fiscal quarter of the call.
  ///   - turns: The call, in order.
  public init(symbol: String, quarter: FiscalQuarter, turns: [Turn]) {
    self.symbol = symbol
    self.quarter = quarter
    self.turns = turns
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case quarter
    case turns = "transcript"
  }
}
