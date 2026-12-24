//
//  TechnicalIndicatorValidationTests.swift
//
//  Technical indicator request validation, optional parameters, and decoding of malformed responses.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import Testing

struct TechnicalIndicatorValidationTests {
  private static func query(_ request: TechnicalIndicatorRequest) throws -> String {
    let items = try URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return items.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&")
  }

  private static func body(meta: [String: Any]? = nil, analysisKey: String = "Technical Analysis: SMA",
                           series: [String: [String: String]] = ["2026-12-22": ["SMA": "254.0320"]]) throws -> Data
  {
    let metadata: [String: Any] = meta ?? [
      "1: Symbol": "IBM", "2: Indicator": "Simple Moving Average (SMA)", "3: Last Refreshed": "2026-12-22",
      "4: Interval": "weekly", "5: Time Period": 10, "6: Series Type": "open", "7: Time Zone": "US/Eastern",
    ]
    return try JSONSerialization.data(withJSONObject: ["Meta Data": metadata, analysisKey: series])
  }

  private static func decodeSMA(_ data: Data) throws -> TechnicalIndicatorSeries {
    try TechnicalIndicatorRequest(indicator: .sma(timePeriod: 10, seriesType: .open), symbol: "IBM", interval: .weekly)
      .responseDataTransformer(data)
  }

  // MARK: - Requests

  @Test func sendsEveryOptionalParameter() throws {
    let request = try TechnicalIndicatorRequest(
      indicator: .macdext(seriesType: .close, fastPeriod: 8, slowPeriod: 21, signalPeriod: 5, fastMAType: .exponential,
                          slowMAType: .weighted, signalMAType: .mesaAdaptive),
      symbol: "IBM", interval: .fiveMinutes, month: YearMonth(year: 2009, month: 1), entitlement: .delayed
    )
    #expect(try Self.query(request) == "function=MACDEXT&symbol=IBM&interval=5min&series_type=close&fastperiod=8&slowperiod=21"
      + "&signalperiod=5&fastmatype=1&slowmatype=2&signalmatype=8&month=2009-01&entitlement=delayed")
  }

  @Test func sendsStochAndUltimateOscillatorParameters() throws {
    let stoch = try TechnicalIndicatorRequest(indicator: .stoch(fastKPeriod: 7, slowKPeriod: 4, slowDPeriod: 4, slowKMAType: .simple,
                                                                slowDMAType: .triangular), symbol: "IBM", interval: .daily)
    #expect(try Self.query(stoch) == "function=STOCH&symbol=IBM&interval=daily&fastkperiod=7&slowkperiod=4&slowdperiod=4"
      + "&slowkmatype=0&slowdmatype=5")
    let ultosc = try TechnicalIndicatorRequest(indicator: .ultosc(timePeriod1: 8, timePeriod2: 16, timePeriod3: 32), symbol: "IBM",
                                               interval: .daily)
    #expect(try Self.query(ultosc) == "function=ULTOSC&symbol=IBM&interval=daily&timeperiod1=8&timeperiod2=16&timeperiod3=32")
  }

  @Test func movingAverageTypeNumbers() {
    #expect(MovingAverageType.allCases.map(\.rawValue) == Array(0 ... 8))
  }

  @Test(arguments: [TechnicalIndicator.sma(timePeriod: 0, seriesType: .close), .rsi(timePeriod: -1, seriesType: .close),
                    .macd(seriesType: .close, fastPeriod: 0), .stoch(slowDPeriod: 0), .ultosc(timePeriod3: 0),
                    .bbands(timePeriod: 5, seriesType: .close, upperDeviation: 0), .adosc(slowPeriod: -3),
                    .mama(seriesType: .close, fastLimit: 0), .mama(seriesType: .close, slowLimit: .nan),
                    .sar(acceleration: -0.1), .sar(maximum: .infinity)])
  func rejectsOutOfRangeParameters(indicator: TechnicalIndicator) {
    #expect(throws: AlphaVantageError.self) { try TechnicalIndicatorRequest(indicator: indicator, symbol: "IBM", interval: .daily) }
  }

  @Test(arguments: [IndicatorInterval.daily, .weekly, .monthly])
  func vwapRequiresIntradayInterval(interval: IndicatorInterval) throws {
    #expect(throws: AlphaVantageError.self) { try TechnicalIndicatorRequest(indicator: .vwap, symbol: "IBM", interval: interval) }
    _ = try TechnicalIndicatorRequest(indicator: .vwap, symbol: "IBM", interval: .oneMinute)
  }

  @Test func monthRequiresIntradayIntervalFrom2000() throws {
    let indicator = TechnicalIndicator.sma(timePeriod: 10, seriesType: .close)
    #expect(throws: AlphaVantageError.self) {
      try TechnicalIndicatorRequest(indicator: indicator, symbol: "IBM", interval: .daily, month: YearMonth(year: 2009, month: 1))
    }
    #expect(throws: AlphaVantageError.self) {
      try TechnicalIndicatorRequest(indicator: indicator, symbol: "IBM", interval: .oneHour, month: YearMonth(year: 1999, month: 12))
    }
    _ = try TechnicalIndicatorRequest(indicator: indicator, symbol: "IBM", interval: .oneHour, month: TechnicalIndicatorRequest.earliestMonth)
  }

  @Test(arguments: ["", "  "])
  func rejectsEmptySymbol(symbol: String) {
    #expect(throws: AlphaVantageError.self) {
      try TechnicalIndicatorRequest(indicator: .obv, symbol: symbol, interval: .daily)
    }
  }

  @Test func intradayIntervals() {
    #expect(IndicatorInterval.allCases.filter(\.isIntraday).map(\.rawValue) == ["1min", "5min", "15min", "30min", "60min"])
  }

  // MARK: - Decoding

  @Test func decodesParametersAndTimeZone() throws {
    let series = try Self.decodeSMA(Self.body())
    #expect(series.parameters == ["Time Period": "10", "Series Type": "open"])
    #expect(series.timeZone.identifier == "US/Eastern")
    #expect(series.values.first?.value == Decimal(string: "254.032"))
    #expect(series.values.first?["SMA"] == Decimal(string: "254.032"))
  }

  @Test func decimalParametersKeepTheirValue() throws {
    let data = try JSONSerialization.data(withJSONObject: [
      "Meta Data": ["1: Symbol": "IBM", "2: Indicator": "MESA Adaptive Moving Average (MAMA)", "3: Last Refreshed": "2026-12-22",
                    "4: Interval": "daily", "5.1: Fast Limit": 0.02, "5.2: Slow Limit": 0.01, "6: Series Type": "close",
                    "7: Time Zone": "US/Eastern Time"],
      "Technical Analysis: MAMA": ["2026-12-22": ["MAMA": "247.7609", "FAMA": "246.1819"]],
    ])
    let series = try TechnicalIndicatorRequest(indicator: .mama(seriesType: .close), symbol: "IBM", interval: .daily)
      .responseDataTransformer(data)
    #expect(series.parameters["Fast Limit"] == "0.02")
    #expect(series.parameters["Slow Limit"] == "0.01")
    #expect(series.values.first?.value == nil)
    #expect(series.values.first?["FAMA"] == Decimal(string: "246.1819"))
  }

  @Test func intradayTimestampsConvertInTheSeriesTimeZone() throws {
    let data = try Self.body(meta: ["1: Symbol": "IBM", "2: Indicator": "SMA", "3: Last Refreshed": "2026-12-22 20:00:00",
                                    "4: Interval": "15min", "5: Time Zone": "US/Eastern"],
                             series: ["2026-12-22 20:00": ["SMA": "1"], "2026-12-22 04:00": ["SMA": "2"]])
    let series = try TechnicalIndicatorRequest(indicator: .sma(timePeriod: 10, seriesType: .close), symbol: "IBM",
                                               interval: .fifteenMinutes).responseDataTransformer(data)
    #expect(series.values.map(\.timestamp.description) == ["2026-12-22 20:00", "2026-12-22 04:00"])
    // 20:00 US/Eastern in December is 01:00 UTC the next day.
    #expect(try series.date(of: #require(series.values.first)) == Date(timeIntervalSince1970: 1797987600))
  }

  @Test(arguments: [
    ["SMA": "254.03x"], ["SMA": ""], ["SMA": "254.03", "EMA": "1"], ["EMA": "254.03"], [:],
  ])
  func malformedFieldsFailDecoding(fields: [String: String]) throws {
    let data = try Self.body(series: ["2026-12-22": fields])
    #expect(throws: DecodingError.self) { try Self.decodeSMA(data) }
  }

  @Test(arguments: ["2026-13-01", "2026-12-22T20:00", "2026-12-22 24:00", "2026-12-22 20:60", "12/22/2026", ""])
  func malformedTimestampsFailDecoding(timestamp: String) throws {
    let data = try Self.body(series: [timestamp: ["SMA": "1"]])
    #expect(throws: DecodingError.self) { try Self.decodeSMA(data) }
  }

  @Test(arguments: ["1: Symbol", "2: Indicator", "3: Last Refreshed", "4: Interval", "7: Time Zone"])
  func missingMetadataFailsDecoding(key: String) {
    var meta: [String: Any] = ["1: Symbol": "IBM", "2: Indicator": "SMA", "3: Last Refreshed": "2026-12-22", "4: Interval": "weekly",
                               "7: Time Zone": "US/Eastern"]
    meta[key] = nil
    #expect(throws: DecodingError.self) { try Self.decodeSMA(Self.body(meta: meta)) }
  }

  @Test(arguments: [("4: Interval", "hourly"), ("7: Time Zone", "Mars/Olympus"), ("3: Last Refreshed", "yesterday"), ("Symbol", "IBM")])
  func malformedMetadataFailsDecoding(key: String, value: String) {
    var meta: [String: Any] = ["1: Symbol": "IBM", "2: Indicator": "SMA", "3: Last Refreshed": "2026-12-22", "4: Interval": "weekly",
                               "7: Time Zone": "US/Eastern"]
    meta[key] = value
    #expect(throws: DecodingError.self) { try Self.decodeSMA(Self.body(meta: meta)) }
  }

  @Test func missingOrDuplicateAnalysisObjectFailsDecoding() throws {
    let missing = try JSONSerialization.data(withJSONObject: ["Meta Data": ["1: Symbol": "IBM"]])
    #expect(throws: DecodingError.self) { try Self.decodeSMA(missing) }
    var object = try #require(JSONSerialization.jsonObject(with: Self.body()) as? [String: Any])
    object["Technical Analysis: EMA"] = ["2026-12-22": ["SMA": "1"]]
    #expect(throws: DecodingError.self) { try Self.decodeSMA(JSONSerialization.data(withJSONObject: object)) }
  }

  @Test func noticeIsNotDecodedAsASeries() throws {
    let notice = try JSONSerialization.data(withJSONObject: ["Information": "Rate limited"])
    #expect(throws: DecodingError.self) { try Self.decodeSMA(notice) }
  }
}
