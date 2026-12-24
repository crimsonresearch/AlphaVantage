//
//  InstitutionalHoldings.swift
//

import Foundation

/// Institutional ownership of an equity, from `INSTITUTIONAL_HOLDINGS`.
public struct InstitutionalHoldings: Codable, Hashable, Sendable {
  /// Holders and shares in one group of the summary.
  public struct Group: Codable, Hashable, Sendable {
    /// Number of holders.
    public let holders: Int
    /// Number of shares.
    public let shares: Int64

    /// Creates a summary group.
    ///
    /// - Parameters:
    ///   - holders: Number of holders.
    ///   - shares: Number of shares.
    public init(holders: Int, shares: Int64) {
      self.holders = holders
      self.shares = shares
    }
  }

  /// Company symbol.
  public let symbol: String
  /// Number of institutional holders.
  public let totalHolders: Int
  /// Shares held by institutions in total.
  public let totalShares: Int64
  /// Holders that increased their position, including new positions, and the shares they added.
  public let increased: Group
  /// Holders that decreased their position, including those who sold out, and the shares they sold.
  public let decreased: Group
  /// Holders with an unchanged position, and the shares they hold.
  public let unchanged: Group
  /// Percentage of shares held by institutions, in percentage points (`"74%"` is `74`).
  public let ownershipPercentage: Double
  /// Each holder, most shares first.
  public let holdings: [InstitutionalHolding]

  /// Creates institutional holdings.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - totalHolders: Number of institutional holders.
  ///   - totalShares: Shares held by institutions.
  ///   - increased: Holders that increased their position.
  ///   - decreased: Holders that decreased their position.
  ///   - unchanged: Holders with an unchanged position.
  ///   - ownershipPercentage: Institutional ownership in percentage points.
  ///   - holdings: Each holder.
  public init(symbol: String, totalHolders: Int, totalShares: Int64, increased: Group, decreased: Group, unchanged: Group,
              ownershipPercentage: Double, holdings: [InstitutionalHolding])
  {
    self.symbol = symbol
    self.totalHolders = totalHolders
    self.totalShares = totalShares
    self.increased = increased
    self.decreased = decreased
    self.unchanged = unchanged
    self.ownershipPercentage = ownershipPercentage
    self.holdings = holdings
  }

  /// Decodes a response; counts arrive as strings.
  ///
  /// - Throws: `DecodingError` if a field is missing, a count is not an integer, or the ownership percentage is
  ///   not a number followed by `%`.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    func count(_ key: CodingKeys) throws -> Int {
      let string = try container.decode(String.self, forKey: key)
      guard let value = Int(string) else {
        throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Not an integer: \(string)")
      }
      return value
    }
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.totalHolders = try count(.totalHolders)
    self.totalShares = try container.decodeInt64String(forKey: .totalShares)
    self.increased = try Group(holders: count(.increasedHolders), shares: container.decodeInt64String(forKey: .increasedShares))
    self.decreased = try Group(holders: count(.decreasedHolders), shares: container.decodeInt64String(forKey: .decreasedShares))
    self.unchanged = try Group(holders: count(.unchangedHolders), shares: container.decodeInt64String(forKey: .unchangedShares))
    self.ownershipPercentage = try container.decodePercentagePointsString(forKey: .ownershipPercentage).doubleValue
    self.holdings = try container.decode([InstitutionalHolding].self, forKey: .holdings)
  }

  /// Encodes in Alpha Vantage's shape, with numbers as strings.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(symbol, forKey: .symbol)
    try container.encode(String(totalHolders), forKey: .totalHolders)
    try container.encode(String(totalShares), forKey: .totalShares)
    try container.encode(String(increased.holders), forKey: .increasedHolders)
    try container.encode(String(increased.shares), forKey: .increasedShares)
    try container.encode(String(decreased.holders), forKey: .decreasedHolders)
    try container.encode(String(decreased.shares), forKey: .decreasedShares)
    try container.encode(String(unchanged.holders), forKey: .unchangedHolders)
    try container.encode(String(unchanged.shares), forKey: .unchangedShares)
    try container.encode("\(ownershipPercentage)%", forKey: .ownershipPercentage)
    try container.encode(holdings, forKey: .holdings)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case totalHolders = "total_institutional_holders"
    case totalShares = "total_institutional_shares"
    case increasedHolders = "holders_with_increased_holdings"
    case increasedShares = "shares_with_increased_holdings"
    case decreasedHolders = "holders_with_decreased_holdings"
    case decreasedShares = "shares_with_decreased_holdings"
    case unchangedHolders = "holders_with_unchanged_holdings"
    case unchangedShares = "shares_with_unchanged_holdings"
    case ownershipPercentage = "total_institutional_ownership_percentage"
    case holdings
  }
}

/// One institution's position in an equity.
public struct InstitutionalHolding: Codable, Hashable, Sendable {
  /// How the position changed since the holder's previous report.
  public enum ChangeType: String, Codable, Hashable, CaseIterable, Sendable {
    case increased
    case decreased
    case unchanged
    /// A new position.
    case initiated
    /// The whole position was sold; ``InstitutionalHolding/sharesHeld`` is `0`.
    case soldOut = "sold out"
  }

  /// Institution's name, as filed. Not unique: separate filers can share a name.
  public let holderName: String
  /// Shares held as of ``lastReported``.
  public let sharesHeld: Int64
  /// Change in shares since the previous report; negative for a decrease.
  public let sharesChanged: Int64
  /// Change in percentage points (`"1.50%"` is `1.5`). `nil` for a new position, which Alpha Vantage reports as `n/a`.
  public let sharesChangedPercentage: Double?
  /// How the position changed.
  public let changeType: ChangeType
  /// Date of the holder's latest report.
  public let lastReported: MarketDay

  /// Creates a holding.
  ///
  /// - Parameters:
  ///   - holderName: Institution's name.
  ///   - sharesHeld: Shares held.
  ///   - sharesChanged: Change in shares.
  ///   - sharesChangedPercentage: Change in percentage points.
  ///   - changeType: How the position changed.
  ///   - lastReported: Date of the latest report.
  public init(holderName: String, sharesHeld: Int64, sharesChanged: Int64, sharesChangedPercentage: Double?,
              changeType: ChangeType, lastReported: MarketDay)
  {
    self.holderName = holderName
    self.sharesHeld = sharesHeld
    self.sharesChanged = sharesChanged
    self.sharesChangedPercentage = sharesChangedPercentage
    self.changeType = changeType
    self.lastReported = lastReported
  }

  /// Decodes a holding.
  ///
  /// - Throws: `DecodingError` if a field is missing, a share count is not an integer, the percentage is neither
  ///   a number followed by `%` nor `n/a`, the change type is unknown, or the date is malformed.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.holderName = try container.decode(String.self, forKey: .holderName)
    self.sharesHeld = try container.decodeInt64String(forKey: .sharesHeld)
    self.sharesChanged = try container.decodeInt64String(forKey: .sharesChanged)
    if try container.decode(String.self, forKey: .sharesChangedPercentage) == "n/a" {
      self.sharesChangedPercentage = nil
    } else {
      self.sharesChangedPercentage = try container.decodePercentagePointsString(forKey: .sharesChangedPercentage).doubleValue
    }
    self.changeType = try container.decode(ChangeType.self, forKey: .changeType)
    self.lastReported = try container.decode(MarketDay.self, forKey: .lastReported)
  }

  /// Encodes in Alpha Vantage's shape: numbers as strings, `n/a` for a missing percentage.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(holderName, forKey: .holderName)
    try container.encode(String(sharesHeld), forKey: .sharesHeld)
    try container.encode(String(sharesChanged), forKey: .sharesChanged)
    try container.encode(sharesChangedPercentage.map { "\($0)%" } ?? "n/a", forKey: .sharesChangedPercentage)
    try container.encode(changeType, forKey: .changeType)
    try container.encode(lastReported, forKey: .lastReported)
  }

  private enum CodingKeys: String, CodingKey {
    case holderName = "holder_name"
    case sharesHeld = "shares_held"
    case sharesChanged = "shares_changed"
    case sharesChangedPercentage = "shares_changed_percentage"
    case changeType = "change_type"
    case lastReported = "last_reported"
  }
}
