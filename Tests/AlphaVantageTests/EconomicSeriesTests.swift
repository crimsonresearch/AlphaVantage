//
//  EconomicSeriesTests.swift
//
//  The commodity and economic indicator endpoints that return an EconomicSeries: requests, decoding and client.
//  Fixtures: https://www.alphavantage.co/query?function=<FUNCTION>&apikey=demo with each endpoint's documented demo
//  parameters (fetched 2026-12-23), trimmed to the first 16 and last 4 data points.
//

@testable import AlphaVantage
import Foundation
import HTTPRequestable
import MockURLProtocol
import Synchronization
import Testing

struct EconomicSeriesTests {
  /// One endpoint: its fixture, request, client call and what the fixture holds.
  struct Case: Sendable, CustomTestStringConvertible {
    let fixture: String
    let function: String
    let request: @Sendable () -> any HTTPRequestConfigurable
    let call: @Sendable (AlphaVantage) async throws -> EconomicSeries
    let query: [String: String]
    let name: String
    let interval: SeriesInterval
    let unit: String
    let first: (String, String?)
    let last: (String, String?)

    var testDescription: String { function }
  }

  static let cases: [Case] = [
    Case(fixture: "WTIMonthly", function: "WTI", request: { EnergyPriceRequest(energy: .wti, interval: .monthly) },
         call: { try await $0.energyPrices(.wti, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Crude Oil Prices WTI", interval: .monthly, unit: "dollars per barrel",
         first: ("2026-11-01", "89.38"), last: ("1986-01-01", "22.93")),
    Case(fixture: "BrentMonthly", function: "BRENT", request: { EnergyPriceRequest(energy: .brent, interval: .monthly) },
         call: { try await $0.energyPrices(.brent, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Crude Oil Prices Brent", interval: .monthly, unit: "dollars per barrel",
         first: ("2026-11-01", "95.66"), last: ("1987-05-01", "18.58")),
    Case(fixture: "NaturalGasMonthly", function: "NATURAL_GAS", request: { EnergyPriceRequest(energy: .naturalGas, interval: .monthly) },
         call: { try await $0.energyPrices(.naturalGas, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Henry Hub Natural Gas Spot Price", interval: .monthly, unit: "dollars per million BTU",
         first: ("2026-11-01", "3.03"), last: ("1997-01-01", "3.45")),
    Case(fixture: "CopperMonthly", function: "COPPER", request: { CommodityPriceRequest(commodity: .copper, interval: .monthly) },
         call: { try await $0.commodityPrices(.copper, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Copper", interval: .monthly, unit: "dollar per metric ton",
         first: ("2026-11-01", "13108.5580952381"), last: ("1980-01-01", nil)),
    Case(fixture: "AluminumMonthly", function: "ALUMINUM", request: { CommodityPriceRequest(commodity: .aluminum, interval: .monthly) },
         call: { try await $0.commodityPrices(.aluminum, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Aluminum", interval: .monthly, unit: "dollar per metric ton",
         first: ("2026-11-01", "3091.6438095238"), last: ("1980-01-01", nil)),
    Case(fixture: "WheatMonthly", function: "WHEAT", request: { CommodityPriceRequest(commodity: .wheat, interval: .monthly) },
         call: { try await $0.commodityPrices(.wheat, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Wheat", interval: .monthly, unit: "dollar per metric ton",
         first: ("2026-11-01", "196.3506125456"), last: ("1980-01-01", nil)),
    Case(fixture: "CornMonthly", function: "CORN", request: { CommodityPriceRequest(commodity: .corn, interval: .monthly) },
         call: { try await $0.commodityPrices(.corn, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Corn", interval: .monthly, unit: "dollar per metric ton",
         first: ("2026-11-01", "210.2918779762"), last: ("1980-01-01", nil)),
    Case(fixture: "CottonMonthly", function: "COTTON", request: { CommodityPriceRequest(commodity: .cotton, interval: .monthly) },
         call: { try await $0.commodityPrices(.cotton, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Cotton", interval: .monthly, unit: "cents per pound",
         first: ("2026-11-01", "89.9476190476"), last: ("1980-01-01", nil)),
    Case(fixture: "SugarMonthly", function: "SUGAR", request: { CommodityPriceRequest(commodity: .sugar, interval: .monthly) },
         call: { try await $0.commodityPrices(.sugar, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Sugar", interval: .monthly, unit: "cents per pound",
         first: ("2026-11-01", "18.189047619"), last: ("1980-01-01", nil)),
    Case(fixture: "CoffeeMonthly", function: "COFFEE", request: { CommodityPriceRequest(commodity: .coffee, interval: .monthly) },
         call: { try await $0.commodityPrices(.coffee, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price of Coffee", interval: .monthly, unit: "cents per pound",
         first: ("2026-11-01", "319.7128571429"), last: ("1980-01-01", nil)),
    Case(fixture: "AllCommoditiesMonthly", function: "ALL_COMMODITIES",
         request: { CommodityPriceRequest(commodity: .allCommodities, interval: .monthly) },
         call: { try await $0.commodityPrices(.allCommodities, interval: .monthly) }, query: ["interval": "monthly"],
         name: "Global Price Index of All Commodities", interval: .monthly, unit: "index 2016=100",
         first: ("2026-11-01", "208.509068928"), last: ("1992-01-01", "48.05488457411397")),
    Case(fixture: "RealGDPAnnual", function: "REAL_GDP", request: { RealGDPRequest(interval: .annual) },
         call: { try await $0.realGDP(interval: .annual) }, query: ["interval": "annual"],
         name: "Real Gross Domestic Product", interval: .annual, unit: "billions of dollars",
         first: ("2025-01-01", "23943.305"), last: ("1929-01-01", "1191.124")),
    Case(fixture: "RealGDPPerCapita", function: "REAL_GDP_PER_CAPITA", request: { EconomicIndicatorRequest(indicator: .realGDPPerCapita) },
         call: { try await $0.economicIndicator(.realGDPPerCapita) }, query: [:],
         name: "Real Gross Domestic Product per Capita", interval: .quarterly, unit: "chained 2012 dollars",
         first: ("2026-07-01", "71909"), last: ("1947-01-01", "15248")),
    Case(fixture: "TreasuryYield10YearMonthly", function: "TREASURY_YIELD",
         request: { TreasuryYieldRequest(interval: .monthly, maturity: .tenYears) },
         call: { try await $0.treasuryYield(interval: .monthly, maturity: .tenYears) },
         query: ["interval": "monthly", "maturity": "10year"],
         name: "10-Year Treasury Constant Maturity Rate", interval: .monthly, unit: "percent",
         first: ("2026-11-01", "4.97"), last: ("1953-04-01", "2.83")),
    Case(fixture: "FederalFundsRateMonthly", function: "FEDERAL_FUNDS_RATE", request: { FederalFundsRateRequest(interval: .monthly) },
         call: { try await $0.federalFundsRate(interval: .monthly) }, query: ["interval": "monthly"],
         name: "Effective Federal Funds Rate", interval: .monthly, unit: "percent",
         first: ("2026-11-01", "3.88"), last: ("1954-07-01", "0.8")),
    Case(fixture: "CPIMonthly", function: "CPI", request: { CPIRequest(interval: .monthly) },
         call: { try await $0.cpi(interval: .monthly) }, query: ["interval": "monthly"],
         name: "Consumer Price Index for all Urban Consumers", interval: .monthly, unit: "index 1982-1984=100",
         first: ("2026-11-01", "336.04"), last: ("1913-01-01", "9.8")),
    Case(fixture: "Inflation", function: "INFLATION", request: { EconomicIndicatorRequest(indicator: .inflation) },
         call: { try await $0.economicIndicator(.inflation) }, query: [:],
         name: "Inflation - US Consumer Prices", interval: .annual, unit: "percent",
         first: ("2024-01-01", "2.94952520485207"), last: ("1960-01-01", "1.4579759862779")),
    Case(fixture: "RetailSales", function: "RETAIL_SALES", request: { EconomicIndicatorRequest(indicator: .retailSales) },
         call: { try await $0.economicIndicator(.retailSales) }, query: [:],
         name: "Advance Retail Sales: Retail Trade", interval: .monthly, unit: "millions of dollars",
         first: ("2026-11-01", "659889"), last: ("1992-01-01", "126717")),
    Case(fixture: "Durables", function: "DURABLES", request: { EconomicIndicatorRequest(indicator: .durables) },
         call: { try await $0.economicIndicator(.durables) }, query: [:],
         name: "Manufacturer New Orders: Durable Goods", interval: .monthly, unit: "millions of dollars",
         first: ("2026-10-01", "350041"), last: ("1992-02-01", "118429")),
    Case(fixture: "Unemployment", function: "UNEMPLOYMENT", request: { EconomicIndicatorRequest(indicator: .unemployment) },
         call: { try await $0.economicIndicator(.unemployment) }, query: [:],
         name: "Unemployment Rate", interval: .monthly, unit: "percent",
         first: ("2026-11-01", "4"), last: ("1948-01-01", "3.4")),
    Case(fixture: "NonfarmPayroll", function: "NONFARM_PAYROLL", request: { EconomicIndicatorRequest(indicator: .nonfarmPayroll) },
         call: { try await $0.economicIndicator(.nonfarmPayroll) }, query: [:],
         name: "Total Nonfarm Payroll", interval: .monthly, unit: "thousands of persons",
         first: ("2026-11-01", "160354"), last: ("1939-01-01", "29296")),
  ]

  private static func queryItems(_ url: URL) -> [String: String] {
    let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
    return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
  }

  private static func decode(_ fixture: String) throws -> EconomicSeries {
    let data = try Bundle.module.mockData(forResource: fixture, withExtension: "json", subdirectory: "TestData")
    return try JSONDecoder().decode(EconomicSeries.self, from: data)
  }

  private static func point(_ date: String, _ value: String?) throws -> EconomicDataPoint {
    try EconomicDataPoint(date: #require(MarketDay(date)), value: value.map { try #require(Decimal(string: $0)) })
  }

  @Test func everySeriesFunctionIsCovered() {
    let covered = Set(Self.cases.map(\.function))
    #expect(covered.count == 21)
    #expect(covered.isSubset(of: Set(Function.allCases.map(\.rawValue))))
    #expect(Set(Energy.allCases.map(\.function.rawValue)).isSubset(of: covered))
    #expect(Set(Commodity.allCases.map(\.function.rawValue)).isSubset(of: covered))
    #expect(Set(EconomicIndicator.allCases.map(\.function.rawValue)).isSubset(of: covered))
  }

  @Test(arguments: cases)
  func requestURL(series: Case) throws {
    let items = try Self.queryItems(series.request().url)
    #expect(items == series.query.merging(["function": series.function]) { $1 })
  }

  @Test(arguments: cases)
  func decodesFixture(series: Case) throws {
    let decoded = try Self.decode(series.fixture)
    #expect(decoded.name == series.name)
    #expect(decoded.interval == series.interval)
    #expect(decoded.unit == series.unit)
    #expect(decoded.data.count == 20)
    #expect(try decoded.data.first == Self.point(series.first.0, series.first.1))
    #expect(try decoded.data.last == Self.point(series.last.0, series.last.1))
    #expect(try JSONDecoder().decode(EconomicSeries.self, from: JSONEncoder().encode(decoded)) == decoded)
  }

  @Test(arguments: cases)
  func clientFetchesSeries(series: Case) async throws {
    let captured = Mutex<URL?>(nil)
    let identifier = UUID().uuidString
    try await MockURLProtocol.respond(withFixture: series.fixture, forIdentifier: identifier) { request in
      captured.withLock { $0 = request.url }
    }
    let decoded = try await series.call(.mocked(testIdentifier: identifier))
    #expect(decoded.name == series.name)
    let items = try Self.queryItems(#require(captured.withLock { $0 }))
    #expect(items == series.query.merging(["function": series.function, "apikey": "demo"]) { $1 })
  }

  @Test func defaultsSendOnlyTheFunction() throws {
    let requests: [any HTTPRequestConfigurable] = [
      EnergyPriceRequest(energy: .wti), CommodityPriceRequest(commodity: .copper), RealGDPRequest(),
      TreasuryYieldRequest(), FederalFundsRateRequest(), CPIRequest(),
    ]
    for request in requests {
      #expect(try Self.queryItems(request.url).keys.sorted() == ["function"])
    }
  }

  @Test func intervalAndMaturityValues() {
    #expect(DailySeriesInterval.allCases.map(\.rawValue) == ["daily", "weekly", "monthly"])
    #expect(MonthlySeriesInterval.allCases.map(\.rawValue) == ["monthly", "quarterly", "annual"])
    #expect(RealGDPInterval.allCases.map(\.rawValue) == ["quarterly", "annual"])
    #expect(CPIInterval.allCases.map(\.rawValue) == ["monthly", "semiannual"])
    #expect(TreasuryMaturity.allCases.map(\.rawValue) == ["3month", "2year", "5year", "7year", "10year", "30year"])
  }

  @Test func missingValuesAreNil() throws {
    let cpi = try Self.decode("CPIMonthly")
    #expect(try cpi.data[13] == Self.point("2025-10-01", nil))
    let copper = try Self.decode("CopperMonthly")
    #expect(copper.data.suffix(4).allSatisfy { $0.value == nil })
    #expect(copper.data.prefix(16).allSatisfy { $0.value != nil })
  }

  @Test(arguments: [#"{"date": "2026-11-01", "value": "89.38x"}"#, #"{"date": "2026-11-01", "value": ""}"#,
                    #"{"date": "2026-11-01", "value": null}"#, #"{"date": "2026-11-01"}"#, #"{"date": "11/2026", "value": "1"}"#,
                    #"{"date": "2026-11-01", "value": 89.38}"#])
  func malformedPointsFailDecoding(json: String) {
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(EconomicDataPoint.self, from: Data(json.utf8)) }
  }

  @Test func unknownIntervalFailsDecoding() {
    let json = #"{"name": "x", "interval": "hourly", "unit": "percent", "data": []}"#
    #expect(throws: DecodingError.self) { try JSONDecoder().decode(EconomicSeries.self, from: Data(json.utf8)) }
  }

  @Test func encodesMissingValueAsDot() throws {
    let encoded = try JSONEncoder().encode(Self.point("1980-01-01", nil))
    #expect(try JSONDecoder().decode([String: String].self, from: encoded) == ["date": "1980-01-01", "value": "."])
  }
}
