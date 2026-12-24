//
//  TechnicalIndicator.swift
//

import Foundation

/// Time between data points of a technical indicator.
public enum IndicatorInterval: String, Codable, Hashable, CaseIterable, Sendable {
  case oneMinute = "1min"
  case fiveMinutes = "5min"
  case fifteenMinutes = "15min"
  case thirtyMinutes = "30min"
  case oneHour = "60min"
  case daily
  case weekly
  case monthly

  /// Whether this is an intraday interval (`1min` to `60min`).
  public var isIntraday: Bool {
    switch self {
    case .oneMinute, .fiveMinutes, .fifteenMinutes, .thirtyMinutes, .oneHour: true
    case .daily, .weekly, .monthly: false
    }
  }
}

/// The price a technical indicator is calculated from (`series_type`).
public enum SeriesType: String, Codable, Hashable, CaseIterable, Sendable {
  case close
  case open
  case high
  case low
}

/// A moving average type, sent as its number (`matype`, `fastmatype` and so on).
public enum MovingAverageType: Int, Codable, Hashable, CaseIterable, Sendable {
  case simple = 0
  case exponential = 1
  case weighted = 2
  case doubleExponential = 3
  case tripleExponential = 4
  case triangular = 5
  case t3 = 6
  case kaufmanAdaptive = 7
  case mesaAdaptive = 8
}

/// A technical indicator with its parameters, for ``TechnicalIndicatorRequest``.
///
/// Each case is one Alpha Vantage function. Required parameters are non-optional; optional ones default to `nil`,
/// which leaves them unsent so Alpha Vantage applies its default. Periods must be at least `1`; limits, acceleration
/// and maximum must be positive and finite.
public enum TechnicalIndicator: Hashable, Sendable {
  // MARK: Moving averages

  /// `SMA`: simple moving average.
  case sma(timePeriod: Int, seriesType: SeriesType)
  /// `EMA`: exponential moving average.
  case ema(timePeriod: Int, seriesType: SeriesType)
  /// `WMA`: weighted moving average.
  case wma(timePeriod: Int, seriesType: SeriesType)
  /// `DEMA`: double exponential moving average.
  case dema(timePeriod: Int, seriesType: SeriesType)
  /// `TEMA`: triple exponential moving average.
  case tema(timePeriod: Int, seriesType: SeriesType)
  /// `TRIMA`: triangular moving average.
  case trima(timePeriod: Int, seriesType: SeriesType)
  /// `KAMA`: Kaufman adaptive moving average.
  case kama(timePeriod: Int, seriesType: SeriesType)
  /// `MAMA`: MESA adaptive moving average, with `FAMA`.
  case mama(seriesType: SeriesType, fastLimit: Double? = nil, slowLimit: Double? = nil)
  /// `VWAP`: volume weighted average price. Intraday intervals only.
  case vwap
  /// `T3`: triple exponential moving average (T3).
  case t3(timePeriod: Int, seriesType: SeriesType)

  // MARK: Momentum

  /// `MACD`: moving average convergence/divergence, with signal and histogram.
  case macd(seriesType: SeriesType, fastPeriod: Int? = nil, slowPeriod: Int? = nil, signalPeriod: Int? = nil)
  /// `MACDEXT`: MACD with controllable moving average types.
  case macdext(seriesType: SeriesType, fastPeriod: Int? = nil, slowPeriod: Int? = nil, signalPeriod: Int? = nil,
               fastMAType: MovingAverageType? = nil, slowMAType: MovingAverageType? = nil, signalMAType: MovingAverageType? = nil)
  /// `STOCH`: stochastic oscillator (slow %K and %D).
  case stoch(fastKPeriod: Int? = nil, slowKPeriod: Int? = nil, slowDPeriod: Int? = nil,
             slowKMAType: MovingAverageType? = nil, slowDMAType: MovingAverageType? = nil)
  /// `STOCHF`: fast stochastic oscillator (fast %K and %D).
  case stochf(fastKPeriod: Int? = nil, fastDPeriod: Int? = nil, fastDMAType: MovingAverageType? = nil)
  /// `RSI`: relative strength index.
  case rsi(timePeriod: Int, seriesType: SeriesType)
  /// `STOCHRSI`: stochastic relative strength index.
  case stochrsi(timePeriod: Int, seriesType: SeriesType, fastKPeriod: Int? = nil, fastDPeriod: Int? = nil,
                fastDMAType: MovingAverageType? = nil)
  /// `WILLR`: Williams' %R.
  case willr(timePeriod: Int)
  /// `ADX`: average directional movement index.
  case adx(timePeriod: Int)
  /// `ADXR`: average directional movement index rating.
  case adxr(timePeriod: Int)
  /// `APO`: absolute price oscillator.
  case apo(seriesType: SeriesType, fastPeriod: Int? = nil, slowPeriod: Int? = nil, maType: MovingAverageType? = nil)
  /// `PPO`: percentage price oscillator.
  case ppo(seriesType: SeriesType, fastPeriod: Int? = nil, slowPeriod: Int? = nil, maType: MovingAverageType? = nil)
  /// `MOM`: momentum.
  case mom(timePeriod: Int, seriesType: SeriesType)
  /// `BOP`: balance of power.
  case bop
  /// `CCI`: commodity channel index.
  case cci(timePeriod: Int)
  /// `CMO`: Chande momentum oscillator.
  case cmo(timePeriod: Int, seriesType: SeriesType)
  /// `ROC`: rate of change, in percent.
  case roc(timePeriod: Int, seriesType: SeriesType)
  /// `ROCR`: rate of change ratio.
  case rocr(timePeriod: Int, seriesType: SeriesType)
  /// `AROON`: Aroon up and down.
  case aroon(timePeriod: Int)
  /// `AROONOSC`: Aroon oscillator.
  case aroonosc(timePeriod: Int)
  /// `MFI`: money flow index.
  case mfi(timePeriod: Int)
  /// `TRIX`: one-day rate of change of a triple smooth EMA.
  case trix(timePeriod: Int, seriesType: SeriesType)
  /// `ULTOSC`: ultimate oscillator.
  case ultosc(timePeriod1: Int? = nil, timePeriod2: Int? = nil, timePeriod3: Int? = nil)
  /// `DX`: directional movement index.
  case dx(timePeriod: Int)
  /// `MINUS_DI`: minus directional indicator.
  case minusDI(timePeriod: Int)
  /// `PLUS_DI`: plus directional indicator.
  case plusDI(timePeriod: Int)
  /// `MINUS_DM`: minus directional movement.
  case minusDM(timePeriod: Int)
  /// `PLUS_DM`: plus directional movement.
  case plusDM(timePeriod: Int)

  // MARK: Bands, ranges and volatility

  /// `BBANDS`: Bollinger bands.
  case bbands(timePeriod: Int, seriesType: SeriesType, upperDeviation: Int? = nil, lowerDeviation: Int? = nil,
              maType: MovingAverageType? = nil)
  /// `MIDPOINT`: (highest value + lowest value) / 2 over the period.
  case midpoint(timePeriod: Int, seriesType: SeriesType)
  /// `MIDPRICE`: (highest high + lowest low) / 2 over the period.
  case midprice(timePeriod: Int)
  /// `SAR`: parabolic SAR.
  case sar(acceleration: Double? = nil, maximum: Double? = nil)
  /// `TRANGE`: true range.
  case trange
  /// `ATR`: average true range.
  case atr(timePeriod: Int)
  /// `NATR`: normalized average true range.
  case natr(timePeriod: Int)

  // MARK: Volume

  /// `AD`: Chaikin A/D line.
  case ad
  /// `ADOSC`: Chaikin A/D oscillator.
  case adosc(fastPeriod: Int? = nil, slowPeriod: Int? = nil)
  /// `OBV`: on balance volume.
  case obv

  // MARK: Hilbert transform

  /// `HT_TRENDLINE`: instantaneous trendline.
  case htTrendline(seriesType: SeriesType)
  /// `HT_SINE`: sine wave and lead sine wave.
  case htSine(seriesType: SeriesType)
  /// `HT_TRENDMODE`: trend (`1`) versus cycle (`0`) mode.
  case htTrendmode(seriesType: SeriesType)
  /// `HT_DCPERIOD`: dominant cycle period.
  case htDCPeriod(seriesType: SeriesType)
  /// `HT_DCPHASE`: dominant cycle phase.
  case htDCPhase(seriesType: SeriesType)
  /// `HT_PHASOR`: phasor components (phase and quadrature).
  case htPhasor(seriesType: SeriesType)

  /// The Alpha Vantage function.
  public var function: Function {
    switch self {
    case .sma: .sma
    case .ema: .ema
    case .wma: .wma
    case .dema: .dema
    case .tema: .tema
    case .trima: .trima
    case .kama: .kama
    case .mama: .mama
    case .vwap: .vwap
    case .t3: .t3
    case .macd: .macd
    case .macdext: .macdext
    case .stoch: .stoch
    case .stochf: .stochf
    case .rsi: .rsi
    case .stochrsi: .stochrsi
    case .willr: .willr
    case .adx: .adx
    case .adxr: .adxr
    case .apo: .apo
    case .ppo: .ppo
    case .mom: .mom
    case .bop: .bop
    case .cci: .cci
    case .cmo: .cmo
    case .roc: .roc
    case .rocr: .rocr
    case .aroon: .aroon
    case .aroonosc: .aroonosc
    case .mfi: .mfi
    case .trix: .trix
    case .ultosc: .ultosc
    case .dx: .dx
    case .minusDI: .minusDI
    case .plusDI: .plusDI
    case .minusDM: .minusDM
    case .plusDM: .plusDM
    case .bbands: .bbands
    case .midpoint: .midpoint
    case .midprice: .midprice
    case .sar: .sar
    case .trange: .trange
    case .atr: .atr
    case .natr: .natr
    case .ad: .ad
    case .adosc: .adosc
    case .obv: .obv
    case .htTrendline: .htTrendline
    case .htSine: .htSine
    case .htTrendmode: .htTrendmode
    case .htDCPeriod: .htDCPeriod
    case .htDCPhase: .htDCPhase
    case .htPhasor: .htPhasor
    }
  }

  /// The fields each data point of this indicator has, as Alpha Vantage names them, for example `["SMA"]` or
  /// `["MACD", "MACD_Signal", "MACD_Hist"]`.
  public var fieldNames: [String] {
    switch self {
    case .mama: ["MAMA", "FAMA"]
    case .macd, .macdext: ["MACD", "MACD_Signal", "MACD_Hist"]
    case .stoch: ["SlowK", "SlowD"]
    case .stochf, .stochrsi: ["FastK", "FastD"]
    case .aroon: ["Aroon Down", "Aroon Up"]
    case .bbands: ["Real Upper Band", "Real Middle Band", "Real Lower Band"]
    case .ad: ["Chaikin A/D"]
    case .htSine: ["SINE", "LEAD SINE"]
    case .htTrendmode: ["TRENDMODE"]
    case .htDCPeriod: ["DCPERIOD"]
    case .htPhasor: ["PHASE", "QUADRATURE"]
    default: [function.rawValue]
    }
  }

  /// The indicator's query parameters, after `function`, `symbol` and `interval`.
  ///
  /// - Throws: `AlphaVantageError.invalid` for a period below `1`, or a limit, acceleration or maximum that is not
  ///   positive and finite.
  func queryItems() throws -> [URLQueryItem] {
    var items = Parameters(function: function.rawValue)
    switch self {
    case .sma(let timePeriod, let seriesType), .ema(let timePeriod, let seriesType), .wma(let timePeriod, let seriesType),
         .dema(let timePeriod, let seriesType), .tema(let timePeriod, let seriesType), .trima(let timePeriod, let seriesType),
         .kama(let timePeriod, let seriesType), .t3(let timePeriod, let seriesType), .rsi(let timePeriod, let seriesType),
         .mom(let timePeriod, let seriesType), .cmo(let timePeriod, let seriesType), .roc(let timePeriod, let seriesType),
         .rocr(let timePeriod, let seriesType), .trix(let timePeriod, let seriesType), .midpoint(let timePeriod, let seriesType):
      try items.period("time_period", timePeriod)
      items.series(seriesType)
    case .mama(let seriesType, let fastLimit, let slowLimit):
      items.series(seriesType)
      try items.positive("fastlimit", fastLimit)
      try items.positive("slowlimit", slowLimit)
    case .vwap, .bop, .trange, .ad, .obv:
      break
    case .macd(let seriesType, let fastPeriod, let slowPeriod, let signalPeriod):
      items.series(seriesType)
      try items.period("fastperiod", fastPeriod)
      try items.period("slowperiod", slowPeriod)
      try items.period("signalperiod", signalPeriod)
    case .macdext(let seriesType, let fastPeriod, let slowPeriod, let signalPeriod, let fastMAType, let slowMAType, let signalMAType):
      items.series(seriesType)
      try items.period("fastperiod", fastPeriod)
      try items.period("slowperiod", slowPeriod)
      try items.period("signalperiod", signalPeriod)
      items.maType("fastmatype", fastMAType)
      items.maType("slowmatype", slowMAType)
      items.maType("signalmatype", signalMAType)
    case .stoch(let fastKPeriod, let slowKPeriod, let slowDPeriod, let slowKMAType, let slowDMAType):
      try items.period("fastkperiod", fastKPeriod)
      try items.period("slowkperiod", slowKPeriod)
      try items.period("slowdperiod", slowDPeriod)
      items.maType("slowkmatype", slowKMAType)
      items.maType("slowdmatype", slowDMAType)
    case .stochf(let fastKPeriod, let fastDPeriod, let fastDMAType):
      try items.period("fastkperiod", fastKPeriod)
      try items.period("fastdperiod", fastDPeriod)
      items.maType("fastdmatype", fastDMAType)
    case .stochrsi(let timePeriod, let seriesType, let fastKPeriod, let fastDPeriod, let fastDMAType):
      try items.period("time_period", timePeriod)
      items.series(seriesType)
      try items.period("fastkperiod", fastKPeriod)
      try items.period("fastdperiod", fastDPeriod)
      items.maType("fastdmatype", fastDMAType)
    case .willr(let timePeriod), .adx(let timePeriod), .adxr(let timePeriod), .cci(let timePeriod), .aroon(let timePeriod),
         .aroonosc(let timePeriod), .mfi(let timePeriod), .dx(let timePeriod), .minusDI(let timePeriod), .plusDI(let timePeriod),
         .minusDM(let timePeriod), .plusDM(let timePeriod), .midprice(let timePeriod), .atr(let timePeriod), .natr(let timePeriod):
      try items.period("time_period", timePeriod)
    case .apo(let seriesType, let fastPeriod, let slowPeriod, let maType), .ppo(let seriesType, let fastPeriod, let slowPeriod, let maType):
      items.series(seriesType)
      try items.period("fastperiod", fastPeriod)
      try items.period("slowperiod", slowPeriod)
      items.maType("matype", maType)
    case .ultosc(let timePeriod1, let timePeriod2, let timePeriod3):
      try items.period("timeperiod1", timePeriod1)
      try items.period("timeperiod2", timePeriod2)
      try items.period("timeperiod3", timePeriod3)
    case .bbands(let timePeriod, let seriesType, let upperDeviation, let lowerDeviation, let maType):
      try items.period("time_period", timePeriod)
      items.series(seriesType)
      try items.period("nbdevup", upperDeviation)
      try items.period("nbdevdn", lowerDeviation)
      items.maType("matype", maType)
    case .sar(let acceleration, let maximum):
      try items.positive("acceleration", acceleration)
      try items.positive("maximum", maximum)
    case .adosc(let fastPeriod, let slowPeriod):
      try items.period("fastperiod", fastPeriod)
      try items.period("slowperiod", slowPeriod)
    case .htTrendline(let seriesType), .htSine(let seriesType), .htTrendmode(let seriesType), .htDCPeriod(let seriesType),
         .htDCPhase(let seriesType), .htPhasor(let seriesType):
      items.series(seriesType)
    }
    return items.items
  }

  /// Collects query items, validating values as they are added.
  private struct Parameters {
    let function: String
    var items: [URLQueryItem] = []

    mutating func period(_ name: String, _ value: Int?) throws {
      guard let value else { return }
      guard value >= 1 else {
        throw AlphaVantageError.invalid("\(function) \(name) must be at least 1, not \(value)")
      }
      items.append(URLQueryItem(name: name, value: String(value)))
    }

    mutating func positive(_ name: String, _ value: Double?) throws {
      guard let value else { return }
      guard value.isFinite, value > 0 else {
        throw AlphaVantageError.invalid("\(function) \(name) must be positive, not \(value)")
      }
      items.append(URLQueryItem(name: name, value: String(value)))
    }

    mutating func series(_ seriesType: SeriesType) {
      items.append(URLQueryItem(name: "series_type", value: seriesType.rawValue))
    }

    mutating func maType(_ name: String, _ value: MovingAverageType?) {
      guard let value else { return }
      items.append(URLQueryItem(name: name, value: String(value.rawValue)))
    }
  }
}
