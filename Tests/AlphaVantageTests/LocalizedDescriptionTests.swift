//
//  LocalizedDescriptionTests.swift
//
//  English display names from Localizable.xcstrings.
//

@testable import AlphaVantage
import Testing

struct LocalizedDescriptionTests {
  @Test func intradayIntervalNames() {
    #expect(IntradayInterval.allCases.map(\.description) == ["1 min", "5 min", "15 min", "30 min", "60 min"])
  }

  @Test func timeSeriesFunctionNames() {
    #expect(Function.timeSeriesDaily.description == "Daily time series")
    #expect(Function.timeSeriesWeekly.description == "Weekly time series")
    #expect(Function.timeSeriesMonthly.description == "Monthly time series")
    #expect(Function.timeSeriesMonthlyAdjusted.description == "Monthly adjusted time series")
  }

  /// Every function has a name in the catalog: a missing key would show the key itself.
  @Test(arguments: Function.allCases)
  func functionHasName(function: Function) {
    #expect(!function.description.isEmpty)
    #expect(!function.description.hasPrefix("function_"))
  }
}
