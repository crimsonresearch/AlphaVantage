//
//  NewsSentimentTests.swift
//
//  NEWS_SENTIMENT request, decoding and client. Real demo data.
//  Fixtures (fetched 2026-11-23), full responses:
//    NewsSentimentAAPL: https://www.alphavantage.co/query?function=NEWS_SENTIMENT&tickers=AAPL&apikey=demo
//                       (50 articles; topics as query values, e.g. `retail_wholesale`; 9 null banners)
//    NewsSentimentCOIN: ...&tickers=COIN,CRYPTO:BTC,FOREX:USD&time_from=20220410T0130&limit=1000
//                       (30 articles despite limit=1000; topics as display names, e.g. `Economy - Monetary`)
//    NewsSentiments:    the package's older 2023 fixture (display-name topics).
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct NewsSentimentTests {
  private func queryItems(_ url: URL?) -> [String: String] {
    guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return [:] }
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private func decode(_ fixture: String) throws -> NewsSentiment {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try NewsSentimentRequest().responseDataTransformer(data)
  }

  private func utc(_ string: String) throws -> Date {
    try #require(ISO8601DateFormatter().date(from: string))
  }

  private static let fixtures = ["NewsSentimentAAPL", "NewsSentimentCOIN", "NewsSentiments"]

  // MARK: - Request

  @Test func noParametersByDefault() throws {
    #expect(try queryItems(NewsSentimentRequest().url) == ["function": "NEWS_SENTIMENT"])
  }

  @Test func allParameters() throws {
    let request = try NewsSentimentRequest(tickers: ["COIN", " CRYPTO:BTC ", "FOREX:USD"], topics: [.technology, .ipo],
                                           timeFrom: utc("2022-04-10T01:30:00Z"), timeTo: utc("2022-04-11T23:59:59Z"),
                                           sort: .relevance, limit: 1000)
    #expect(try queryItems(request.url) == [
      "function": "NEWS_SENTIMENT", "tickers": "COIN,CRYPTO:BTC,FOREX:USD", "topics": "technology,ipo",
      "time_from": "20220410T0130", "time_to": "20220411T2359", "sort": "RELEVANCE", "limit": "1000",
    ])
  }

  @Test func timesAreSentInUTC() throws {
    // 9:30 in New York (EDT, UTC-4) is 13:30 UTC.
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
    let newYork = try #require(calendar.date(from: DateComponents(year: 2024, month: 7, day: 1, hour: 9, minute: 30)))
    #expect(try queryItems(NewsSentimentRequest(timeFrom: newYork).url)["time_from"] == "20240701T1330")
  }

  @Test(arguments: NewsSort.allCases)
  func sortValues(sort: NewsSort) throws {
    #expect(try queryItems(NewsSentimentRequest(sort: sort).url)["sort"] == sort.rawValue)
  }

  @Test func everyTopicHasItsQueryValue() throws {
    let items = try queryItems(NewsSentimentRequest(topics: NewsTopics.allCases).url)
    #expect(items["topics"]?.split(separator: ",").count == 15)
    #expect(items["topics"]?.contains("mergers_and_acquisitions") == true)
  }

  @Test(arguments: [0, -1, 1001])
  func rejectsLimitOutOfRange(limit: Int) {
    #expect(throws: AlphaVantageError.self) { try NewsSentimentRequest(limit: limit) }
  }

  @Test func acceptsLimitBounds() throws {
    _ = try NewsSentimentRequest(limit: 1)
    _ = try NewsSentimentRequest(limit: 1000)
  }

  @Test(arguments: [[String](), [""], ["AAPL", " "], ["AAPL,MSFT"]])
  func rejectsInvalidTickers(tickers: [String]) {
    #expect(throws: AlphaVantageError.self) { try NewsSentimentRequest(tickers: tickers) }
  }

  @Test func rejectsEmptyTopicsAndReversedRange() throws {
    #expect(throws: AlphaVantageError.self) { try NewsSentimentRequest(topics: []) }
    let later = try utc("2022-04-11T00:00:00Z"), earlier = try utc("2022-04-10T00:00:00Z")
    #expect(throws: AlphaVantageError.self) { try NewsSentimentRequest(timeFrom: later, timeTo: earlier) }
  }

  // MARK: - Decoding

  @Test func decodesHeader() throws {
    let news = try decode("NewsSentimentAAPL")
    #expect(news.items == 50)
    #expect(news.feed.count == 50)
    #expect(news.sentimentScoreDefinition.hasPrefix("x <= -0.35: Bearish"))
    #expect(news.relevanceScoreDefinition.hasPrefix("0 < x <= 1"))
  }

  @Test func decodesArticle() throws {
    let article = try #require(decode("NewsSentimentAAPL").feed.first)
    #expect(article.title == "Best Buy's First Report Card Under Bonfig Lands as Holiday Season Kicks Off")
    #expect(article.url.host() == "finance.biggo.com")
    #expect(try article.timePublished == utc("2026-11-23T22:35:18Z"))
    #expect(article.authors.isEmpty)
    #expect(article.bannerImage?.host() == "img.biggo.com")
    #expect(article.source == "BigGo Finance")
    #expect(article.categoryWithinSource == "General")
    #expect(article.topics == [
      .init(topic: .earnings, relevanceScore: 0.925241), .init(topic: .retailWholesale, relevanceScore: 0.845903),
      .init(topic: .financialMarkets, relevanceScore: 0.641257), .init(topic: .technology, relevanceScore: 0.644443),
    ])
    #expect(article.overallSentimentScore == 0.179717)
    #expect(article.overallSentimentLabel == .somewhatBullish)
    #expect(article.tickerSentiment.first == .init(ticker: "BBY", relevanceScore: 1, sentimentScore: 0.338062, sentimentLabel: .somewhatBullish))
    #expect(article.tickerSentiment.last?.sentimentLabel == .neutral)
  }

  @Test func decodesDisplayNameTopicsAndPrefixedTickers() throws {
    let news = try decode("NewsSentimentCOIN")
    #expect(news.items == 30)
    let first = try #require(news.feed.first)
    #expect(first.authors == ["Tyler Warner"])
    #expect(first.categoryWithinSource == "n/a")
    #expect(first.topics.map(\.topic) == [.technology, .finance, .blockchain, .economyMonetary, .ipo, .financialMarkets,
                                          .manufacturing, .earnings, .realEstate])
    #expect(news.feed.allSatisfy { article in ["COIN", "CRYPTO:BTC", "FOREX:USD"].allSatisfy { ticker in article.tickerSentiment.contains { $0.ticker == ticker } } })
    let topics = Set(news.feed.flatMap { $0.topics.map(\.topic) })
    #expect(topics.isSuperset(of: [.economyMonetary, .realEstate, .mergersAndAcquisitions, .economyFiscal, .economyMacro]))
  }

  @Test func nullBannerDecodesAsNil() throws {
    #expect(try decode("NewsSentimentAAPL").feed.filter { $0.bannerImage == nil }.count == 9)
  }

  @Test(arguments: fixtures)
  func scoresAreInRangeAndMatchTheirLabels(fixture: String) throws {
    func expectedLabel(_ score: Double) -> NewsSentimentLabel {
      score <= -0.35 ? .bearish : score <= -0.15 ? .somewhatBearish : score < 0.15 ? .neutral : score < 0.35 ? .somewhatBullish : .bullish
    }
    for article in try decode(fixture).feed {
      #expect(expectedLabel(article.overallSentimentScore) == article.overallSentimentLabel, "\(article.title)")
      for ticker in article.tickerSentiment {
        #expect(ticker.relevanceScore > 0 && ticker.relevanceScore <= 1)
        #expect(expectedLabel(ticker.sentimentScore) == ticker.sentimentLabel, "\(ticker.ticker)")
      }
      #expect(article.topics.allSatisfy { $0.relevanceScore > 0 && $0.relevanceScore <= 1 })
    }
  }

  @Test(arguments: fixtures)
  func latestFirstByDefault(fixture: String) throws {
    let times = try decode(fixture).feed.map(\.timePublished)
    #expect(times == times.sorted(by: >))
  }

  // MARK: - Topic and label spellings

  @Test(arguments: NewsTopics.allCases)
  func topicDecodesFromEitherSpelling(topic: NewsTopics) {
    #expect(NewsTopics(responseName: topic.rawValue) == topic)
    #expect(NewsTopics(responseName: topic.displayName) == topic)
  }

  @Test func documentationSpellingsDecode() {
    #expect(NewsTopics(responseName: "Economy - Fiscal Policy") == .economyFiscal)
    #expect(NewsTopics(responseName: "Economy - Monetary Policy") == .economyMonetary)
    #expect(NewsTopics(responseName: "Economy - Macro/Overall") == .economyMacro)
  }

  @Test(arguments: ["Crypto", "technology ", "TECHNOLOGY", ""])
  func unknownTopicFailsDecoding(name: String) {
    #expect(NewsTopics(responseName: name) == nil)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(NewsTopics.self, from: JSONEncoder().encode(name)) }
  }

  @Test func labelAcceptsUnderscore() throws {
    #expect(try JSONDecoder().decode(NewsSentimentLabel.self, from: Data(#""Somewhat_Bullish""#.utf8)) == .somewhatBullish)
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(NewsSentimentLabel.self, from: Data(#""Very Bullish""#.utf8)) }
  }

  // MARK: - Times

  @Test func newsTimeParsesBothFormats() throws {
    #expect(try NewsTime.date(from: "20261123T223518") == utc("2026-11-23T22:35:18Z"))
    #expect(try NewsTime.date(from: "20220410T0130") == utc("2022-04-10T01:30:00Z"))
  }

  @Test(arguments: ["2026-11-23T22:35:18", "20261123 223518", "20261323T2235", "20261123T2460", "20261123T22351", ""])
  func newsTimeRejectsMalformed(string: String) {
    #expect(NewsTime.date(from: string) == nil)
  }

  @Test func encodedArticleRoundTrips() throws {
    let news = try decode("NewsSentimentCOIN")
    #expect(try JSONDecoder().decode(NewsSentiment.self, from: JSONEncoder().encode(news)) == news)
  }

  // MARK: - Client

  @Test func clientSendsParametersAndDecodes() async throws {
    let captured = Mutex<URL?>(nil)
    let testIdentifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: "NewsSentimentCOIN", forIdentifier: testIdentifier) { request in
      captured.withLock { $0 = request.url }
    }
    let api = AlphaVantage.mocked(testIdentifier: testIdentifier)
    let news = try await api.newsSentiment(tickers: ["COIN", "CRYPTO:BTC", "FOREX:USD"], timeFrom: utc("2022-04-10T01:30:00Z"),
                                           limit: 1000)
    #expect(news.feed.count == 30)
    let items = queryItems(captured.withLock { $0 })
    #expect(items["tickers"] == "COIN,CRYPTO:BTC,FOREX:USD")
    #expect(items["time_from"] == "20220410T0130")
    #expect(items["limit"] == "1000")
    #expect(items["apikey"] == "demo")
  }
}
