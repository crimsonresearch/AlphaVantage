//
//  NewsTopics.swift
//
//
//  Created by Waqar Malik on 11/19/23.
//

import Foundation

/// A `NEWS_SENTIMENT` topic. `rawValue` is what the `topics` query parameter takes.
///
/// Responses name topics either by `rawValue` (`retail_wholesale`) or by display name
/// (`Retail & Wholesale`); decoding accepts both.
public enum NewsTopics: String, Hashable, CaseIterable, Sendable, Codable {
  case blockchain
  case earnings
  case ipo
  case mergersAndAcquisitions = "mergers_and_acquisitions"
  case financialMarkets = "financial_markets"
  case economyFiscal = "economy_fiscal" // Economy - Fiscal Policy (e.g., tax reform, government spending)
  case economyMonetary = "economy_monetary" // Economy - Monetary Policy (e.g., interest rates, inflation)
  case economyMacro = "economy_macro" // Economy - Macro/Overall
  case energyTransportation = "energy_transportation"
  case finance
  case lifeSciences = "life_sciences"
  case manufacturing
  case realEstate = "real_estate"
  case retailWholesale = "retail_wholesale"
  case technology

  /// The display name Alpha Vantage uses in some responses, for example `Economy - Monetary`.
  public var displayName: String {
    switch self {
    case .blockchain: "Blockchain"
    case .earnings: "Earnings"
    case .ipo: "IPO"
    case .mergersAndAcquisitions: "Mergers & Acquisitions"
    case .financialMarkets: "Financial Markets"
    case .economyFiscal: "Economy - Fiscal"
    case .economyMonetary: "Economy - Monetary"
    case .economyMacro: "Economy - Macro"
    case .energyTransportation: "Energy & Transportation"
    case .finance: "Finance"
    case .lifeSciences: "Life Sciences"
    case .manufacturing: "Manufacturing"
    case .realEstate: "Real Estate & Construction"
    case .retailWholesale: "Retail & Wholesale"
    case .technology: "Technology"
    }
  }

  /// Spellings seen in responses and documentation besides `rawValue` and `displayName`.
  private var alternateNames: [String] {
    switch self {
    case .economyFiscal: ["Economy - Fiscal Policy"]
    case .economyMonetary: ["Economy - Monetary Policy"]
    case .economyMacro: ["Economy - Macro/Overall"]
    case .realEstate: ["Real Estate"]
    default: []
    }
  }

  /// Creates a topic from any spelling Alpha Vantage uses: `rawValue` or a display name.
  ///
  /// - Parameter name: The topic as it appears in a response, for example `retail_wholesale` or `Retail & Wholesale`.
  /// - Returns: `nil` for an unknown topic.
  public init?(responseName name: String) {
    if let topic = NewsTopics(rawValue: name) {
      self = topic
      return
    }
    guard let topic = NewsTopics.allCases.first(where: { $0.displayName == name || $0.alternateNames.contains(name) }) else {
      return nil
    }
    self = topic
  }

  /// Decodes a topic from any spelling Alpha Vantage uses.
  ///
  /// - Throws: `DecodingError.dataCorrupted` for an unknown topic.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    let name = try container.decode(String.self)
    guard let topic = NewsTopics(responseName: name) else {
      throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unknown news topic: \(name)")
    }
    self = topic
  }

  /// Encodes as `rawValue`.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(rawValue)
  }
}

extension NewsTopics: CustomStringConvertible {
  public var description: String {
    rawValue
  }
}
