//
//  EconomicIndicatorRequests.swift
//

import Foundation
import HTTPRequestable

/// A US economic indicator that takes no parameters.
public enum EconomicIndicator: String, Codable, Hashable, CaseIterable, Sendable {
	/// Real GDP per capita, quarterly, in chained 2012 dollars.
	case realGDPPerCapita
	/// Annual inflation rate of consumer prices, in percent.
	case inflation
	/// Advance retail sales, monthly, in millions of dollars.
	case retailSales
	/// Manufacturers' new orders of durable goods, monthly, in millions of dollars.
	case durables
	/// Unemployment rate, monthly, in percent.
	case unemployment
	/// Total nonfarm payroll, monthly, in thousands of persons.
	case nonfarmPayroll

	/// The Alpha Vantage function for this indicator.
	public var function: Function {
		switch self {
		case .realGDPPerCapita: .realGDPPerCapita
		case .inflation: .inflation
		case .retailSales: .retailSales
		case .durables: .durables
		case .unemployment: .unemployment
		case .nonfarmPayroll: .nonfarmPayroll
		}
	}
}

/// `quarterly` or `annual`, for `REAL_GDP`.
public enum RealGDPInterval: String, Codable, Hashable, CaseIterable, Sendable {
	case quarterly
	case annual
}

/// `monthly` or `semiannual`, for `CPI`.
public enum CPIInterval: String, Codable, Hashable, CaseIterable, Sendable {
	case monthly
	case semiannual
}

/// A US Treasury maturity, for `TREASURY_YIELD`.
public enum TreasuryMaturity: String, Codable, Hashable, CaseIterable, Sendable {
	case threeMonths = "3month"
	case twoYears = "2year"
	case fiveYears = "5year"
	case sevenYears = "7year"
	case tenYears = "10year"
	case thirtyYears = "30year"
}

/// `REAL_GDP_PER_CAPITA`, `INFLATION`, `RETAIL_SALES`, `DURABLES`, `UNEMPLOYMENT` or `NONFARM_PAYROLL`.
@Endpoint
public struct EconomicIndicatorRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates an economic indicator request.
	///
	/// - Parameter indicator: The indicator.
	public init(indicator: EconomicIndicator) {
		queryItems.append(URLQueryItem(name: "function", value: indicator.function.rawValue))
	}
}

/// `REAL_GDP`: US real gross domestic product, in billions of dollars.
@Endpoint(queryItems: ["function": Function.realGDP.rawValue])
public struct RealGDPRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates a real GDP request.
	///
	/// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.annual`.
	public init(interval: RealGDPInterval? = nil) {
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
	}
}

/// `TREASURY_YIELD`: the US Treasury yield for one maturity, in percent.
@Endpoint(queryItems: ["function": Function.treasuryYield.rawValue])
public struct TreasuryYieldRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates a Treasury yield request. Parameters left `nil` are not sent.
	///
	/// - Parameters:
	///   - interval: Time between data points. Alpha Vantage defaults to `.monthly`.
	///   - maturity: The maturity. Alpha Vantage defaults to `.tenYears`.
	public init(interval: DailySeriesInterval? = nil, maturity: TreasuryMaturity? = nil) {
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
		if let maturity {
			queryItems.append(URLQueryItem(name: "maturity", value: maturity.rawValue))
		}
	}
}

/// `FEDERAL_FUNDS_RATE`: the effective federal funds rate, in percent.
@Endpoint(queryItems: ["function": Function.federalFundsRate.rawValue])
public struct FederalFundsRateRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates a federal funds rate request.
	///
	/// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
	public init(interval: DailySeriesInterval? = nil) {
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
	}
}

/// `CPI`: the US consumer price index for all urban consumers (1982–1984 = 100).
@Endpoint(queryItems: ["function": Function.cpi.rawValue])
public struct CPIRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates a consumer price index request.
	///
	/// - Parameter interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
	public init(interval: CPIInterval? = nil) {
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
	}
}
