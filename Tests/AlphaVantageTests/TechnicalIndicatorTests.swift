//
//  TechnicalIndicatorTests.swift
//
//  The 53 technical indicator functions: requests, decoding and client.
//  Fixtures: each function's documented demo URL, https://www.alphavantage.co/query?function=<FUNCTION>&<query>&apikey=demo
//  with the query below (fetched 2026-12-23), trimmed to the first 12 and last 3 data points.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct TechnicalIndicatorTests {
  /// One function: the indicator, the demo URL's query after `function`, and what the fixture holds.
  struct Case: Sendable, CustomTestStringConvertible {
    let function: String
    let indicator: TechnicalIndicator
    let interval: IndicatorInterval
    let query: String
    let first: (timestamp: String, fields: [String: String])
    let last: String
    let name: String

    init(_ function: String, _ indicator: TechnicalIndicator, _ interval: IndicatorInterval, _ query: String,
         first: (String, [String: String]), last: String, name: String)
    {
      self.function = function
      self.indicator = indicator
      self.interval = interval
      self.query = query
      self.first = first
      self.last = last
      self.name = name
    }

    var fixture: String { "TechnicalIndicator" + function.replacingOccurrences(of: "_", with: "") }
    var testDescription: String { function }
  }

  static let cases: [Case] = [
    Case("SMA", .sma(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["SMA": "254.0320"]), last: "2000-01-14", name: "Simple Moving Average (SMA)"),
    Case("EMA", .ema(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["EMA": "257.5690"]), last: "2000-01-14", name: "Exponential Moving Average (EMA)"),
    Case("WMA", .wma(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["WMA": "260.7230"]), last: "2000-01-14", name: "Weighted Moving Average (WMA)"),
    Case("DEMA", .dema(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["DEMA": "270.1393"]), last: "2000-03-17", name: "Double Exponential Moving Average (DEMA)"),
    Case("TEMA", .tema(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["TEMA": "278.3137"]), last: "2000-05-19", name: "Triple Exponential Moving Average (TEMA)"),
    Case("TRIMA", .trima(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["TRIMA": "250.7115"]), last: "2000-01-14", name: "Triangular Exponential Moving Average (TRIMA)"),
    Case("KAMA", .kama(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["KAMA": "258.3246"]), last: "2000-01-21", name: "Kaufman Adaptive Moving Average (KAMA)"),
    Case("MAMA", .mama(seriesType: .close, fastLimit: 0.02), .daily, "symbol=IBM&interval=daily&series_type=close&fastlimit=0.02",
         first: ("2026-12-22", ["MAMA": "247.7609", "FAMA": "246.1819"]), last: "1999-12-16", name: "MESA Adaptive Moving Average (MAMA)"),
    Case("VWAP", .vwap, .fifteenMinutes, "symbol=IBM&interval=15min",
         first: ("2026-12-22 20:00", ["VWAP": "281.1774"]), last: "2026-11-23 04:00", name: "Volume Weighted Average Price (VWAP)"),
    Case("T3", .t3(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["T3": "243.9315"]), last: "2000-11-24", name: "Triple Exponential Moving Average (T3)"),
    Case("MACD", .macd(seriesType: .open), .daily, "symbol=IBM&interval=daily&series_type=open",
         first: ("2026-12-22", ["MACD": "8.8671", "MACD_Signal": "8.6067", "MACD_Hist": "0.2604"]), last: "1999-12-17", name: "Moving Average Convergence/Divergence (MACD)"),
    Case("MACDEXT", .macdext(seriesType: .open), .daily, "symbol=IBM&interval=daily&series_type=open",
         first: ("2026-12-22", ["MACD": "18.2670", "MACD_Signal": "16.1655", "MACD_Hist": "2.1015"]), last: "1999-12-17", name: "MACD with Controllable MA Type (MACDEXT)"),
    Case("STOCH", .stoch(), .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["SlowK": "78.1293", "SlowD": "61.6169"]), last: "1999-11-11", name: "Stochastic (STOCH)"),
    Case("STOCHF", .stochf(), .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["FastK": "82.6442", "FastD": "78.1293"]), last: "1999-11-09", name: "Stochastic Fast (STOCHF)"),
    Case("RSI", .rsi(timePeriod: 10, seriesType: .open), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=open",
         first: ("2026-12-22", ["RSI": "63.9290"]), last: "2000-01-21", name: "Relative Strength Index (RSI)"),
    Case("STOCHRSI", .stochrsi(timePeriod: 10, seriesType: .close, fastKPeriod: 6, fastDMAType: .exponential), .daily, "symbol=IBM&interval=daily&time_period=10&series_type=close&fastkperiod=6&fastdmatype=1",
         first: ("2026-12-22", ["FastK": "92.3726", "FastD": "84.6024"]), last: "1999-11-24", name: "Stochastic Relative Strength Index (STOCHRSI)"),
    Case("WILLR", .willr(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["WILLR": "-34.1533"]), last: "1999-11-12", name: "Williams' %R (WILLR)"),
    Case("ADX", .adx(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["ADX": "29.3561"]), last: "1999-11-29", name: "Average Directional Movement Index (ADX)"),
    Case("ADXR", .adxr(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["ADXR": "32.5698"]), last: "1999-12-10", name: "Average Directional Movement Index Rating (ADXR)"),
    Case("APO", .apo(seriesType: .close, fastPeriod: 10, maType: .exponential), .daily, "symbol=IBM&interval=daily&series_type=close&fastperiod=10&matype=1",
         first: ("2026-12-22", ["APO": "10.2159"]), last: "1999-12-07", name: "Absolute Price Oscillator (APO)"),
    Case("PPO", .ppo(seriesType: .close, fastPeriod: 10, maType: .exponential), .daily, "symbol=IBM&interval=daily&series_type=close&fastperiod=10&matype=1",
         first: ("2026-12-22", ["PPO": "3.8747"]), last: "1999-12-07", name: "Percentage Price Oscillator (PPO)"),
    Case("MOM", .mom(timePeriod: 10, seriesType: .close), .daily, "symbol=IBM&interval=daily&time_period=10&series_type=close",
         first: ("2026-12-22", ["MOM": "-5.4300"]), last: "1999-11-15", name: "Momentum (MOM)"),
    Case("BOP", .bop, .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["BOP": "0.1441"]), last: "1999-11-01", name: "Balance Of Power (BOP)"),
    Case("CCI", .cci(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["CCI": "64.5699"]), last: "1999-11-12", name: "Commodity Channel Index (CCI)"),
    Case("CMO", .cmo(timePeriod: 10, seriesType: .close), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=close",
         first: ("2026-12-22", ["CMO": "30.3297"]), last: "2000-01-21", name: "Chande Momentum Oscillator (CMO)"),
    Case("ROC", .roc(timePeriod: 10, seriesType: .close), .weekly, "symbol=IBM&interval=weekly&time_period=10&series_type=close",
         first: ("2026-12-22", ["ROC": "21.7801"]), last: "2000-01-21", name: "Rate of change : ((price/prevPrice)-1)*100"),
    Case("ROCR", .rocr(timePeriod: 10, seriesType: .close), .daily, "symbol=IBM&interval=daily&time_period=10&series_type=close",
         first: ("2026-12-22", ["ROCR": "0.9810"]), last: "1999-11-15", name: "Rate of change ratio: (price/prevPrice)"),
    Case("AROON", .aroon(timePeriod: 14), .daily, "symbol=IBM&interval=daily&time_period=14",
         first: ("2026-12-22", ["Aroon Down": "0.0000", "Aroon Up": "35.7143"]), last: "1999-11-19", name: "Aroon (AROON)"),
    Case("AROONOSC", .aroonosc(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["AROONOSC": "-40.0000"]), last: "1999-11-15", name: "Aroon Oscillator (AROONOSC)"),
    Case("MFI", .mfi(timePeriod: 10), .weekly, "symbol=IBM&interval=weekly&time_period=10",
         first: ("2026-12-22", ["MFI": "60.5358"]), last: "2000-01-21", name: "Money Flow Index (MFI)"),
    Case("TRIX", .trix(timePeriod: 10, seriesType: .close), .daily, "symbol=IBM&interval=daily&time_period=10&series_type=close",
         first: ("2026-12-22", ["TRIX": "0.5927"]), last: "1999-12-10", name: "1-day Rate-Of-Change (ROC) of a Triple Smooth EMA (TRIX)"),
    Case("ULTOSC", .ultosc(), .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["ULTOSC": "48.3295"]), last: "1999-12-10", name: "Ultimate Oscillator (ULTOSC)"),
    Case("DX", .dx(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["DX": "31.0815"]), last: "1999-11-15", name: "Directional Movement Index (DX)"),
    Case("MINUS_DI", .minusDI(timePeriod: 10), .weekly, "symbol=IBM&interval=weekly&time_period=10",
         first: ("2026-12-22", ["MINUS_DI": "17.6639"]), last: "2000-01-21", name: "Minus Directional Indicator (MINUS_DI)"),
    Case("PLUS_DI", .plusDI(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["PLUS_DI": "27.9999"]), last: "1999-11-15", name: "Plus Directional Indicator (PLUS_DI)"),
    Case("MINUS_DM", .minusDM(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["MINUS_DM": "13.9026"]), last: "1999-11-12", name: "Minus Directional Movement (MINUS_DM)"),
    Case("PLUS_DM", .plusDM(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["PLUS_DM": "26.4424"]), last: "1999-11-12", name: "Plus Directional Movement (PLUS_DM)"),
    Case("BBANDS", .bbands(timePeriod: 5, seriesType: .close, upperDeviation: 3, lowerDeviation: 3), .weekly, "symbol=IBM&interval=weekly&time_period=5&series_type=close&nbdevup=3&nbdevdn=3",
         first: ("2026-12-22", ["Real Upper Band": "304.9330", "Real Middle Band": "270.2660", "Real Lower Band": "235.5990"]), last: "1999-12-10", name: "Bollinger Bands (BBANDS)"),
    Case("MIDPOINT", .midpoint(timePeriod: 10, seriesType: .close), .daily, "symbol=IBM&interval=daily&time_period=10&series_type=close",
         first: ("2026-12-22", ["MIDPOINT": "274.6150"]), last: "1999-11-12", name: "MidPoint over period (MIDPOINT)"),
    Case("MIDPRICE", .midprice(timePeriod: 10), .daily, "symbol=IBM&interval=daily&time_period=10",
         first: ("2026-12-22", ["MIDPRICE": "276.3150"]), last: "1999-11-12", name: "Midpoint Price over period (MIDPRICE)"),
    Case("SAR", .sar(acceleration: 0.05, maximum: 0.25), .weekly, "symbol=IBM&interval=weekly&acceleration=0.05&maximum=0.25",
         first: ("2026-12-22", ["SAR": "237.9172"]), last: "1999-11-19", name: "Parabolic SAR (SAR)"),
    Case("TRANGE", .trange, .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["TRANGE": "5.2750"]), last: "1999-11-02", name: "True Range (TRANGE)"),
    Case("ATR", .atr(timePeriod: 14), .daily, "symbol=IBM&interval=daily&time_period=14",
         first: ("2026-12-22", ["ATR": "9.2899"]), last: "1999-11-19", name: "Average True Range (ATR)"),
    Case("NATR", .natr(timePeriod: 14), .weekly, "symbol=IBM&interval=weekly&time_period=14",
         first: ("2026-12-22", ["NATR": "7.1934"]), last: "2000-02-18", name: "Normalized Average True Range (NATR)"),
    Case("AD", .ad, .daily, "symbol=IBM&interval=daily",
         first: ("2026-12-22", ["Chaikin A/D": "788187428.1802"]), last: "1999-11-01", name: "Chaikin A/D Line"),
    Case("ADOSC", .adosc(fastPeriod: 5), .daily, "symbol=IBM&interval=daily&fastperiod=5",
         first: ("2026-12-22", ["ADOSC": "-3154183.3734"]), last: "1999-11-12", name: "Chaikin A/D Oscillator (ADOSC)"),
    Case("OBV", .obv, .weekly, "symbol=IBM&interval=weekly",
         first: ("2026-12-22", ["OBV": "1360577598.0000"]), last: "1999-11-12", name: "On Balance Volume (OBV)"),
    Case("HT_TRENDLINE", .htTrendline(seriesType: .close), .daily, "symbol=IBM&interval=daily&series_type=close",
         first: ("2026-12-22", ["HT_TRENDLINE": "257.0678"]), last: "2000-02-01", name: "Hilbert Transform - Instantaneous Trendline (HT_TRENDLINE)"),
    Case("HT_SINE", .htSine(seriesType: .close), .daily, "symbol=IBM&interval=daily&series_type=close",
         first: ("2026-12-22", ["SINE": "-0.3845", "LEAD SINE": "-0.9246"]), last: "2000-02-01", name: "Hilbert Transform - SineWave (HT_SINE)"),
    Case("HT_TRENDMODE", .htTrendmode(seriesType: .close), .weekly, "symbol=IBM&interval=weekly&series_type=close",
         first: ("2026-12-22", ["TRENDMODE": "1"]), last: "1999-11-12", name: "Hilbert Transform - Trend vs Cycle Mode (HT_TRENDMODE)"),
    Case("HT_DCPERIOD", .htDCPeriod(seriesType: .close), .daily, "symbol=IBM&interval=daily&series_type=close",
         first: ("2026-12-22", ["DCPERIOD": "25.0590"]), last: "1999-12-16", name: "Hilbert Transform - Dominant Cycle Period (HT_DCPERIOD)"),
    Case("HT_DCPHASE", .htDCPhase(seriesType: .close), .daily, "symbol=IBM&interval=daily&series_type=close",
         first: ("2026-12-22", ["HT_DCPHASE": "202.6140"]), last: "2000-02-01", name: "Hilbert Transform - Dominant Cycle Phase (HT_DCPHASE)"),
    Case("HT_PHASOR", .htPhasor(seriesType: .close), .weekly, "symbol=IBM&interval=weekly&series_type=close",
         first: ("2026-12-22", ["PHASE": "-7.2277", "QUADRATURE": "-9.4454"]), last: "2000-06-23", name: "Hilbert Transform - Phasor Components (HT_PHASOR)"),
  ]

  private static func query(_ url: URL) -> String {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return items.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&")
  }

  private static func decode(_ testCase: Case) throws -> TechnicalIndicatorSeries {
    let data = try Bundle.module.mockData(forResource: testCase.fixture, withExtension: "json", subdirectory: "TestData")
    return try TechnicalIndicatorRequest(indicator: testCase.indicator, symbol: "IBM", interval: testCase.interval)
      .responseDataTransformer(data)
  }

  @Test func everyIndicatorFunctionIsCovered() {
    let functions = Self.cases.map(\.function)
    #expect(Set(functions).count == 53)
    #expect(Self.cases.allSatisfy { $0.indicator.function.rawValue == $0.function })
  }

  @Test(arguments: cases)
  func requestMatchesDemoURL(testCase: Case) throws {
    let request = try TechnicalIndicatorRequest(indicator: testCase.indicator, symbol: "IBM", interval: testCase.interval)
    #expect(try Self.query(request.url) == "function=\(testCase.function)&\(testCase.query)")
  }

  @Test(arguments: cases)
  func decodesFixture(testCase: Case) throws {
    let series = try Self.decode(testCase)
    #expect(series.symbol == "IBM")
    #expect(series.indicatorName == testCase.name)
    #expect(series.interval == testCase.interval)
    #expect(series.timeZone.identifier == "US/Eastern")
    #expect(series.values.count == 15)
    let first = try #require(series.values.first)
    #expect(first.timestamp.description == testCase.first.timestamp)
    #expect(first.fields == testCase.first.fields.compactMapValues { Decimal(string: $0) })
    #expect(first.fields.count == testCase.first.fields.count)
    #expect(Set(first.fields.keys) == Set(testCase.indicator.fieldNames))
    #expect(series.values.last?.timestamp.description == testCase.last)
    #expect(series.values.map(\.timestamp) == series.values.map(\.timestamp).sorted(by: >))
    #expect(series.date(of: first) != nil)
    #expect(try JSONDecoder().decode(TechnicalIndicatorSeries.self, from: JSONEncoder().encode(series)) == series)
  }

  @Test(arguments: cases)
  func clientFetchesIndicator(testCase: Case) async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: testCase.fixture, forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let series = try await AlphaVantage.mocked(testIdentifier: identifier)
      .technicalIndicator(testCase.indicator, symbol: "IBM", interval: testCase.interval)
    #expect(series.values.count == 15)
    #expect(try Self.query(#require(captured.withLock { $0 })) == "function=\(testCase.function)&\(testCase.query)&apikey=demo")
  }
}
