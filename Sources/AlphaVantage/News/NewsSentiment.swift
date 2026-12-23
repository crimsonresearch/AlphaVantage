//
//  NewsSentiment.swift
//

import Foundation

/// Sentiment bucket for a score: `x <= -0.35` bearish, up to `-0.15` somewhat bearish, below `0.15` neutral,
/// below `0.35` somewhat bullish, otherwise bullish.
public enum NewsSentimentLabel: String, Codable, Hashable, CaseIterable, Sendable {
  case bearish = "Bearish"
  case somewhatBearish = "Somewhat-Bearish"
  case neutral = "Neutral"
  case somewhatBullish = "Somewhat-Bullish"
  case bullish = "Bullish"

  /// Decodes a label. Accepts `_` as well as `-` (`Somewhat_Bullish`), which Alpha Vantage's own definition text uses.
  ///
  /// - Throws: `DecodingError.dataCorrupted` for an unknown label.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let name = try container.decode(String.self)
    guard let label = NewsSentimentLabel(rawValue: name.replacingOccurrences(of: "_", with: "-")) else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown sentiment label: \(name)")
    }
    self = label
  }
}

/// News articles with sentiment, from `NEWS_SENTIMENT`.
///
/// Scores are `Double`: they are not currency.
public struct NewsSentiment: Codable, Hashable, Sendable {
  /// Number of articles in `feed`.
  public let items: Int
  /// How sentiment scores map to labels, as Alpha Vantage describes it.
  public let sentimentScoreDefinition: String
  /// How relevance scores are defined, as Alpha Vantage describes it.
  public let relevanceScoreDefinition: String
  /// Matching articles, in the requested sort order.
  public let feed: [NewsArticle]

  /// Creates a news result.
  ///
  /// - Parameters:
  ///   - items: Number of articles.
  ///   - sentimentScoreDefinition: How sentiment scores map to labels.
  ///   - relevanceScoreDefinition: How relevance scores are defined.
  ///   - feed: The articles.
  public init(items: Int, sentimentScoreDefinition: String, relevanceScoreDefinition: String, feed: [NewsArticle]) {
    self.items = items
    self.sentimentScoreDefinition = sentimentScoreDefinition
    self.relevanceScoreDefinition = relevanceScoreDefinition
    self.feed = feed
  }

  /// Decodes a news response. `items` arrives as a string.
  ///
  /// - Throws: `DecodingError` if a field is missing or malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let itemsString = try container.decode(String.self, forKey: .items)
    guard let items = Int(itemsString) else {
      throw DecodingError.dataCorruptedError(forKey: .items, in: container, debugDescription: "Not an integer: \(itemsString)")
    }
    self.items = items
    self.sentimentScoreDefinition = try container.decode(String.self, forKey: .sentimentScoreDefinition)
    self.relevanceScoreDefinition = try container.decode(String.self, forKey: .relevanceScoreDefinition)
    self.feed = try container.decode([NewsArticle].self, forKey: .feed)
  }

  /// Encodes in Alpha Vantage's shape.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(String(items), forKey: .items)
    try container.encode(sentimentScoreDefinition, forKey: .sentimentScoreDefinition)
    try container.encode(relevanceScoreDefinition, forKey: .relevanceScoreDefinition)
    try container.encode(feed, forKey: .feed)
  }

  private enum CodingKeys: String, CodingKey {
    case items
    case sentimentScoreDefinition = "sentiment_score_definition"
    case relevanceScoreDefinition = "relevance_score_definition"
    case feed
  }
}

/// One news article with its topics and sentiment.
public struct NewsArticle: Codable, Hashable, Sendable {
  /// A topic the article covers, with how relevant it is.
  public struct Topic: Codable, Hashable, Sendable {
    /// The topic.
    public let topic: NewsTopics
    /// Relevance, `0` (exclusive) to `1`.
    public let relevanceScore: Double

    /// Creates a topic relevance.
    ///
    /// - Parameters:
    ///   - topic: The topic.
    ///   - relevanceScore: Relevance, `0` to `1`.
    public init(topic: NewsTopics, relevanceScore: Double) {
      self.topic = topic
      self.relevanceScore = relevanceScore
    }

    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.topic = try container.decode(NewsTopics.self, forKey: .topic)
      self.relevanceScore = try container.decodeDoubleString(forKey: .relevanceScore)
    }

    public func encode(to encoder: any Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(topic, forKey: .topic)
      try container.encode(String(relevanceScore), forKey: .relevanceScore)
    }

    private enum CodingKeys: String, CodingKey {
      case topic
      case relevanceScore = "relevance_score"
    }
  }

  /// Sentiment toward one ticker mentioned in the article.
  public struct TickerSentiment: Codable, Hashable, Sendable {
    /// Ticker, for example `AAPL`, `CRYPTO:BTC` or `FOREX:USD`.
    public let ticker: String
    /// How relevant the article is to the ticker, `0` (exclusive) to `1`.
    public let relevanceScore: Double
    /// Sentiment toward the ticker.
    public let sentimentScore: Double
    /// Bucket for `sentimentScore`.
    public let sentimentLabel: NewsSentimentLabel

    /// Creates a ticker sentiment.
    ///
    /// - Parameters:
    ///   - ticker: The ticker.
    ///   - relevanceScore: Relevance, `0` to `1`.
    ///   - sentimentScore: Sentiment score.
    ///   - sentimentLabel: Bucket for the score.
    public init(ticker: String, relevanceScore: Double, sentimentScore: Double, sentimentLabel: NewsSentimentLabel) {
      self.ticker = ticker
      self.relevanceScore = relevanceScore
      self.sentimentScore = sentimentScore
      self.sentimentLabel = sentimentLabel
    }

    public init(from decoder: any Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.ticker = try container.decode(String.self, forKey: .ticker)
      self.relevanceScore = try container.decodeDoubleString(forKey: .relevanceScore)
      self.sentimentScore = try container.decodeDoubleString(forKey: .sentimentScore)
      self.sentimentLabel = try container.decode(NewsSentimentLabel.self, forKey: .sentimentLabel)
    }

    public func encode(to encoder: any Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(ticker, forKey: .ticker)
      try container.encode(String(relevanceScore), forKey: .relevanceScore)
      try container.encode(String(sentimentScore), forKey: .sentimentScore)
      try container.encode(sentimentLabel, forKey: .sentimentLabel)
    }

    private enum CodingKeys: String, CodingKey {
      case ticker
      case relevanceScore = "relevance_score"
      case sentimentScore = "ticker_sentiment_score"
      case sentimentLabel = "ticker_sentiment_label"
    }
  }

  /// Headline.
  public let title: String
  /// Link to the article.
  public let url: URL
  /// Publication time. Alpha Vantage sends `YYYYMMDDTHHMMSS` in UTC.
  public let timePublished: Date
  /// Authors; may be empty.
  public let authors: [String]
  /// Summary text.
  public let summary: String
  /// Banner image, when the article has one.
  public let bannerImage: URL?
  /// Publisher name, for example `Decrypt.co`.
  public let source: String
  /// Section within the source; `n/a` when there is none.
  public let categoryWithinSource: String
  /// Publisher domain, for example `decrypt.co`.
  public let sourceDomain: String
  /// Topics covered, with relevance.
  public let topics: [Topic]
  /// Overall sentiment of the article.
  public let overallSentimentScore: Double
  /// Bucket for `overallSentimentScore`.
  public let overallSentimentLabel: NewsSentimentLabel
  /// Sentiment toward each ticker mentioned.
  public let tickerSentiment: [TickerSentiment]

  /// Creates an article.
  ///
  /// - Parameters:
  ///   - title: Headline.
  ///   - url: Link to the article.
  ///   - timePublished: Publication time.
  ///   - authors: Authors.
  ///   - summary: Summary text.
  ///   - bannerImage: Banner image.
  ///   - source: Publisher name.
  ///   - categoryWithinSource: Section within the source.
  ///   - sourceDomain: Publisher domain.
  ///   - topics: Topics covered.
  ///   - overallSentimentScore: Overall sentiment.
  ///   - overallSentimentLabel: Bucket for the overall sentiment.
  ///   - tickerSentiment: Sentiment toward each ticker.
  public init(title: String, url: URL, timePublished: Date, authors: [String], summary: String, bannerImage: URL?,
              source: String, categoryWithinSource: String, sourceDomain: String, topics: [Topic],
              overallSentimentScore: Double, overallSentimentLabel: NewsSentimentLabel, tickerSentiment: [TickerSentiment])
  {
    self.title = title
    self.url = url
    self.timePublished = timePublished
    self.authors = authors
    self.summary = summary
    self.bannerImage = bannerImage
    self.source = source
    self.categoryWithinSource = categoryWithinSource
    self.sourceDomain = sourceDomain
    self.topics = topics
    self.overallSentimentScore = overallSentimentScore
    self.overallSentimentLabel = overallSentimentLabel
    self.tickerSentiment = tickerSentiment
  }

  /// Decodes an article.
  ///
  /// - Throws: `DecodingError` if a field is missing, a URL or the publication time is malformed, a topic or
  ///   label is unknown, or a score is not a number.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.title = try container.decode(String.self, forKey: .title)
    self.url = try Self.decodeURL(container, .url)
    let published = try container.decode(String.self, forKey: .timePublished)
    guard let date = NewsTime.date(from: published) else {
      throw DecodingError.dataCorruptedError(forKey: .timePublished, in: container,
                                             debugDescription: "Not a YYYYMMDDTHHMMSS time: \(published)")
    }
    self.timePublished = date
    self.authors = try container.decode([String].self, forKey: .authors)
    self.summary = try container.decode(String.self, forKey: .summary)
    self.bannerImage = try container.decodeNil(forKey: .bannerImage) ? nil : Self.decodeURL(container, .bannerImage)
    self.source = try container.decode(String.self, forKey: .source)
    self.categoryWithinSource = try container.decode(String.self, forKey: .categoryWithinSource)
    self.sourceDomain = try container.decode(String.self, forKey: .sourceDomain)
    self.topics = try container.decode([Topic].self, forKey: .topics)
    // Unlike every other score, this one is usually a JSON number; accept a string too.
    if let score = try? container.decode(Double.self, forKey: .overallSentimentScore) {
      self.overallSentimentScore = score
    } else {
      self.overallSentimentScore = try container.decodeDoubleString(forKey: .overallSentimentScore)
    }
    self.overallSentimentLabel = try container.decode(NewsSentimentLabel.self, forKey: .overallSentimentLabel)
    self.tickerSentiment = try container.decode([TickerSentiment].self, forKey: .tickerSentiment)
  }

  private static func decodeURL(_ container: KeyedDecodingContainer<CodingKeys>, _ key: CodingKeys) throws -> URL {
    let string = try container.decode(String.self, forKey: key)
    guard let url = URL(string: string), url.scheme != nil else {
      throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Not a URL: \(string)")
    }
    return url
  }

  /// Encodes in Alpha Vantage's shape.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(title, forKey: .title)
    try container.encode(url.absoluteString, forKey: .url)
    try container.encode(NewsTime.string(from: timePublished, seconds: true), forKey: .timePublished)
    try container.encode(authors, forKey: .authors)
    try container.encode(summary, forKey: .summary)
    try container.encode(bannerImage?.absoluteString, forKey: .bannerImage)
    try container.encode(source, forKey: .source)
    try container.encode(categoryWithinSource, forKey: .categoryWithinSource)
    try container.encode(sourceDomain, forKey: .sourceDomain)
    try container.encode(topics, forKey: .topics)
    try container.encode(overallSentimentScore, forKey: .overallSentimentScore)
    try container.encode(overallSentimentLabel, forKey: .overallSentimentLabel)
    try container.encode(tickerSentiment, forKey: .tickerSentiment)
  }

  private enum CodingKeys: String, CodingKey {
    case title
    case url
    case timePublished = "time_published"
    case authors
    case summary
    case bannerImage = "banner_image"
    case source
    case categoryWithinSource = "category_within_source"
    case sourceDomain = "source_domain"
    case topics
    case overallSentimentScore = "overall_sentiment_score"
    case overallSentimentLabel = "overall_sentiment_label"
    case tickerSentiment = "ticker_sentiment"
  }
}

/// `NEWS_SENTIMENT` times: `YYYYMMDDTHHMMSS` in responses, `YYYYMMDDTHHMM` in `time_from`/`time_to`, all UTC.
enum NewsTime {
  private static let utc = TimeZone(identifier: "UTC") ?? .gmt

  /// Parses `YYYYMMDDTHHMMSS` or `YYYYMMDDTHHMM` as UTC.
  static func date(from string: String) -> Date? {
    let bytes = Array(string.utf8)
    guard bytes.count == 15 || bytes.count == 13, bytes[8] == UInt8(ascii: "T"),
          bytes.enumerated().allSatisfy({ $0.offset == 8 || (UInt8(ascii: "0") ... UInt8(ascii: "9")).contains($0.element) })
    else {
      return nil
    }
    // Every byte but the `T` is an ASCII digit (checked above).
    func number(_ range: Range<Int>) -> Int { bytes[range].reduce(0) { $0 * 10 + Int($1 - UInt8(ascii: "0")) } }
    let hour = number(9 ..< 11), minute = number(11 ..< 13), second = bytes.count == 15 ? number(13 ..< 15) : 0
    guard let day = MarketDay(year: number(0 ..< 4), month: number(4 ..< 6), day: number(6 ..< 8)),
          hour < 24, minute < 60, second < 60
    else {
      return nil
    }
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = utc
    return calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day,
                                              hour: hour, minute: minute, second: second))
  }

  /// Formats `date` in UTC as `YYYYMMDDTHHMM`, or `YYYYMMDDTHHMMSS` with `seconds`.
  static func string(from date: Date, seconds: Bool = false) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = utc
    let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
    func pad(_ value: Int?, _ width: Int) -> String {
      let text = String(value ?? 0)
      return String(repeating: "0", count: max(0, width - text.count)) + text
    }
    let base = pad(parts.year, 4) + pad(parts.month, 2) + pad(parts.day, 2) + "T" + pad(parts.hour, 2) + pad(parts.minute, 2)
    return seconds ? base + pad(parts.second, 2) : base
  }
}
