//
//  LocalizedDescriptionTests.swift
//
//  English display names from Localizable.xcstrings.
//

@testable import AlphaVantage
import Foundation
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

  @Test func everyFunctionIsListedOnce() {
    #expect(Function.allCases.count == 128)
    #expect(Set(Function.allCases).count == 128)
    #expect(Set(Function.allCases.map(\.rawValue)).count == 128)
  }

  @Test func unknownFunctionShowsItsQueryValue() {
    let future = Function(rawValue: "SOME_NEW_FUNCTION")
    #expect(future.description == "SOME_NEW_FUNCTION")
    #expect(!Function.allCases.contains(future))
    #expect(Function(rawValue: "TIME_SERIES_DAILY") == .timeSeriesDaily)
  }

  @Test func functionCodesAsItsQueryValue() throws {
    let data = try JSONEncoder().encode([Function.sma, .timeSeriesDaily])
    #expect(String(decoding: data, as: UTF8.self) == #"["SMA","TIME_SERIES_DAILY"]"#)
    #expect(try JSONDecoder().decode([Function].self, from: data) == [.sma, .timeSeriesDaily])
  }
}
