//
//  CommodityRequests.swift
//

import Foundation
import HTTPRequestable

/// An energy commodity with daily prices: `WTI`, `BRENT` or `NATURAL_GAS`.
public enum Energy: String, Codable, Hashable, CaseIterable, Sendable {
	/// West Texas Intermediate crude oil, in dollars per barrel.
	case wti
	/// Brent crude oil, in dollars per barrel.
	case brent
	/// Henry Hub natural gas spot price, in dollars per million BTU.
	case naturalGas

	/// The Alpha Vantage function for this commodity.
	public var function: Function {
		switch self {
		case .wti: .wti
		case .brent: .brent
		case .naturalGas: .naturalGas
		}
	}
}

/// A metal or agricultural commodity with monthly prices, or the global index of all commodities.
public enum Commodity: String, Codable, Hashable, CaseIterable, Sendable {
	/// Copper, in dollars per metric ton.
	case copper
	/// Aluminum, in dollars per metric ton.
	case aluminum
	/// Wheat, in dollars per metric ton.
	case wheat
	/// Corn, in dollars per metric ton.
	case corn
	/// Cotton, in cents per pound.
	case cotton
	/// Sugar, in cents per pound.
	case sugar
	/// Coffee, in cents per pound.
	case coffee
	/// Global price index of all commodities (2016 = 100).
	case allCommodities

	/// The Alpha Vantage function for this commodity.
	public var function: Function {
		switch self {
		case .copper: .copper
		case .aluminum: .aluminum
		case .wheat: .wheat
		case .corn: .corn
		case .cotton: .cotton
		case .sugar: .sugar
		case .coffee: .coffee
		case .allCommodities: .allCommodities
		}
	}
}

/// `WTI`, `BRENT` or `NATURAL_GAS`: energy prices.
@Endpoint
public struct EnergyPriceRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates an energy price request.
	///
	/// - Parameters:
	///   - energy: The commodity.
	///   - interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
	public init(energy: Energy, interval: DailySeriesInterval? = nil) {
		queryItems.append(URLQueryItem(name: "function", value: energy.function.rawValue))
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
	}
}

/// `COPPER`, `ALUMINUM`, `WHEAT`, `CORN`, `COTTON`, `SUGAR`, `COFFEE` or `ALL_COMMODITIES`: global commodity prices.
@Endpoint
public struct CommodityPriceRequest: HTTPRequestConfigurable {
	public typealias ResultType = EconomicSeries

	/// Creates a commodity price request.
	///
	/// - Parameters:
	///   - commodity: The commodity.
	///   - interval: Time between data points. Left `nil`, it is not sent and Alpha Vantage uses `.monthly`.
	public init(commodity: Commodity, interval: MonthlySeriesInterval? = nil) {
		queryItems.append(URLQueryItem(name: "function", value: commodity.function.rawValue))
		if let interval {
			queryItems.append(URLQueryItem(name: "interval", value: interval.rawValue))
		}
	}
}
