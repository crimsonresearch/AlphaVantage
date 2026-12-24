//
//  CongressTrade.swift
//

import Foundation

/// Stock trades disclosed by US congressional representatives, from `CONGRESS_TRADES`.
public struct CongressTrades: Codable, Hashable, Sendable {
  /// The symbol queried, or `nil` when the query was by politician only.
  public let symbol: String?
  /// The politician queried, or `nil` when the query was by symbol only.
  public let bioguideID: String?
  /// Disclosed trades, newest transaction first.
  public let trades: [CongressTrade]

  /// Creates a set of congress trades.
  ///
  /// - Parameters:
  ///   - symbol: The symbol queried.
  ///   - bioguideID: The politician queried.
  ///   - trades: Disclosed trades.
  public init(symbol: String?, bioguideID: String?, trades: [CongressTrade]) {
    self.symbol = symbol
    self.bioguideID = bioguideID
    self.trades = trades
  }

  /// Decodes a response. An empty `symbol` or `bioguide_id` (the one not queried) decodes as `nil`.
  ///
  /// - Throws: `DecodingError` if `trades` is missing or a trade fails to decode.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.symbol = try container.decodeIfPresent(String.self, forKey: .symbol).flatMap { $0.isEmpty ? nil : $0 }
    self.bioguideID = try container.decodeIfPresent(String.self, forKey: .bioguideID).flatMap { $0.isEmpty ? nil : $0 }
    self.trades = try container.decode([CongressTrade].self, forKey: .trades)
  }

  /// Encodes in Alpha Vantage's shape, with an empty string for a field not queried.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(symbol ?? "", forKey: .symbol)
    try container.encode(bioguideID ?? "", forKey: .bioguideID)
    try container.encode(trades, forKey: .trades)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case bioguideID = "bioguide_id"
    case trades
  }
}

/// One stock trade disclosed by a member of Congress.
///
/// Disclosures report amounts as ranges (for example 1,001 to 15,000 dollars), so the value is ``amountMin`` to
/// ``amountMax``. Fields Alpha Vantage sends inconsistently (``assetTypeCode``, ``party``, ``filingStatus``) are
/// kept as the raw strings.
public struct CongressTrade: Codable, Hashable, Sendable {
  /// Chamber of Congress.
  public enum Chamber: String, Codable, Hashable, CaseIterable, Sendable {
    case house = "HOUSE"
    case senate = "SENATE"
  }

  /// Whether the trade was a purchase, a sale or something else.
  public enum TransactionType: String, Codable, Hashable, CaseIterable, Sendable {
    case buy = "BUY"
    case sell = "SELL"
    case other = "OTHER"
  }

  /// Whose account the trade was in.
  public enum Owner: String, Codable, Hashable, CaseIterable, Sendable {
    /// The member themselves (`SELF`).
    case member = "SELF"
    case spouse = "SPOUSE"
    case joint = "JOINT"
    case dependentChild = "DEPENDENT_CHILD"
    case other = "OTHER"
  }

  /// Whether the ticker was in the disclosure or inferred by Alpha Vantage from the asset name.
  public enum TickerSource: String, Codable, Hashable, CaseIterable, Sendable {
    case reported
    case inferred
  }

  /// How Alpha Vantage extracted a trade from a paper filing.
  public struct Extraction: Codable, Hashable, Sendable {
    /// Extraction method, for example `vision_ocr`.
    public let method: String
    /// Confidence, for example `validated`.
    public let confidence: String?
    /// Checks applied during extraction.
    public let flags: [String]
    /// Page of the filing the trade came from.
    public let sourcePage: Int?
    /// Row on that page.
    public let sourceRow: Int?
    /// SHA-256 of the extraction artifact.
    public let artifactSHA256: String?

    /// Creates extraction details.
    ///
    /// - Parameters:
    ///   - method: Extraction method.
    ///   - confidence: Confidence.
    ///   - flags: Checks applied.
    ///   - sourcePage: Page of the filing.
    ///   - sourceRow: Row on that page.
    ///   - artifactSHA256: SHA-256 of the artifact.
    public init(method: String, confidence: String?, flags: [String], sourcePage: Int?, sourceRow: Int?, artifactSHA256: String?) {
      self.method = method
      self.confidence = confidence
      self.flags = flags
      self.sourcePage = sourcePage
      self.sourceRow = sourceRow
      self.artifactSHA256 = artifactSHA256
    }
  }

  /// Chamber of Congress.
  public let chamber: Chamber
  /// Politician's name as disclosed, for example `Hon. Ed Case`.
  public let politician: String
  /// Congressional Bioguide ID, for example `C001055`, when known.
  public let bioguideID: String?
  /// Politician's normalized name, for example `Ed Case`, when known.
  public let politicianCanonical: String?
  /// Party as sent, for example `D` or `R`, when known.
  public let party: String?
  /// Two-letter state, when known.
  public let state: String?
  /// House district, for example `HI01`; `nil` for senators.
  public let stateDistrict: String?
  /// Traded symbol.
  public let symbol: String
  /// Ticker as written in the disclosure; `nil` when Alpha Vantage inferred ``symbol``.
  public let tickerReported: String?
  /// Whether ``symbol`` was reported or inferred.
  public let tickerSource: TickerSource
  /// Asset as described in the disclosure.
  public let assetName: String
  /// Asset type as sent (`ST`, `Stock`, `OP` and others, inconsistently), when given.
  public let assetTypeCode: String?
  /// Buy, sell or other.
  public let transactionType: TransactionType
  /// Trade date.
  public let transactionDate: MarketDay
  /// Date the member was notified of the trade, when given.
  public let notificationDate: MarketDay?
  /// Lower bound of the disclosed amount range, when given.
  public let amountMin: Decimal?
  /// Upper bound of the disclosed amount range, when given.
  public let amountMax: Decimal?
  /// Whose account the trade was in.
  public let owner: Owner
  /// Filing status as sent, for example `NEW` or `AMENDED`, when given.
  public let filingStatus: String?
  /// Date the disclosure was filed.
  public let filedDate: MarketDay
  /// How the trade was extracted from a paper filing; `nil` for electronically filed trades.
  public let extraction: Extraction?

  /// Creates a congress trade.
  ///
  /// - Parameters:
  ///   - chamber: Chamber of Congress.
  ///   - politician: Politician's name as disclosed.
  ///   - bioguideID: Bioguide ID.
  ///   - politicianCanonical: Normalized name.
  ///   - party: Party.
  ///   - state: State.
  ///   - stateDistrict: House district.
  ///   - symbol: Traded symbol.
  ///   - tickerReported: Ticker as written in the disclosure.
  ///   - tickerSource: Whether the symbol was reported or inferred.
  ///   - assetName: Asset description.
  ///   - assetTypeCode: Asset type as sent.
  ///   - transactionType: Buy, sell or other.
  ///   - transactionDate: Trade date.
  ///   - notificationDate: Notification date.
  ///   - amountMin: Lower bound of the amount range.
  ///   - amountMax: Upper bound of the amount range.
  ///   - owner: Whose account.
  ///   - filingStatus: Filing status as sent.
  ///   - filedDate: Filing date.
  ///   - extraction: Paper-filing extraction details.
  public init(chamber: Chamber, politician: String, bioguideID: String?, politicianCanonical: String?, party: String?,
              state: String?, stateDistrict: String?, symbol: String, tickerReported: String?, tickerSource: TickerSource,
              assetName: String, assetTypeCode: String?, transactionType: TransactionType, transactionDate: MarketDay,
              notificationDate: MarketDay?, amountMin: Decimal?, amountMax: Decimal?, owner: Owner, filingStatus: String?,
              filedDate: MarketDay, extraction: Extraction?)
  {
    self.chamber = chamber
    self.politician = politician
    self.bioguideID = bioguideID
    self.politicianCanonical = politicianCanonical
    self.party = party
    self.state = state
    self.stateDistrict = stateDistrict
    self.symbol = symbol
    self.tickerReported = tickerReported
    self.tickerSource = tickerSource
    self.assetName = assetName
    self.assetTypeCode = assetTypeCode
    self.transactionType = transactionType
    self.transactionDate = transactionDate
    self.notificationDate = notificationDate
    self.amountMin = amountMin
    self.amountMax = amountMax
    self.owner = owner
    self.filingStatus = filingStatus
    self.filedDate = filedDate
    self.extraction = extraction
  }

  /// The disclosed amount range, when given.
  public var amountRange: ClosedRange<Decimal>? {
    guard let amountMin, let amountMax else { return nil }
    return amountMin ... amountMax
  }

  /// Decodes a trade.
  ///
  /// - Throws: `DecodingError` if a required field is missing, an enum value is unknown, a date or amount is
  ///   malformed, only one amount bound is present or the minimum exceeds the maximum, or extraction details are
  ///   present without a method.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    self.chamber = try container.decode(Chamber.self, forKey: .chamber)
    self.politician = try container.decode(String.self, forKey: .politician)
    self.bioguideID = try container.decodeIfPresent(String.self, forKey: .bioguideID)
    self.politicianCanonical = try container.decodeIfPresent(String.self, forKey: .politicianCanonical)
    self.party = try container.decodeIfPresent(String.self, forKey: .party)
    self.state = try container.decodeIfPresent(String.self, forKey: .state)
    self.stateDistrict = try container.decodeIfPresent(String.self, forKey: .stateDistrict)
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.tickerReported = try container.decodeIfPresent(String.self, forKey: .tickerReported)
    self.tickerSource = try container.decode(TickerSource.self, forKey: .tickerSource)
    self.assetName = try container.decode(String.self, forKey: .assetName)
    self.assetTypeCode = try container.decodeIfPresent(String.self, forKey: .assetTypeCode)
    self.transactionType = try container.decode(TransactionType.self, forKey: .transactionType)
    self.transactionDate = try container.decode(MarketDay.self, forKey: .transactionDate)
    self.notificationDate = try container.decodeIfPresent(MarketDay.self, forKey: .notificationDate)
    let amountMin = try container.decodeOptionalDecimalString(forKey: .amountMin)
    let amountMax = try container.decodeOptionalDecimalString(forKey: .amountMax)
    switch (amountMin, amountMax) {
    case (nil, nil):
      break
    case (let min?, let max?) where min <= max:
      break
    default:
      throw DecodingError.dataCorruptedError(forKey: .amountMax, in: container,
                                             debugDescription: "Inconsistent amount range: \(String(describing: amountMin)) to \(String(describing: amountMax))")
    }
    self.amountMin = amountMin
    self.amountMax = amountMax
    self.owner = try container.decode(Owner.self, forKey: .owner)
    self.filingStatus = try container.decodeIfPresent(String.self, forKey: .filingStatus)
    self.filedDate = try container.decode(MarketDay.self, forKey: .filedDate)

    let method = try container.decodeIfPresent(String.self, forKey: .extractionMethod)
    let confidence = try container.decodeIfPresent(String.self, forKey: .extractionConfidence)
    let flags = try container.decodeIfPresent([String].self, forKey: .extractionFlags)
    let sourcePage = try container.decodeIfPresent(Int.self, forKey: .sourcePage)
    let sourceRow = try container.decodeIfPresent(Int.self, forKey: .sourceRow)
    let sha256 = try container.decodeIfPresent(String.self, forKey: .extractionArtifactSHA256)
    if let method {
      self.extraction = Extraction(method: method, confidence: confidence, flags: flags ?? [], sourcePage: sourcePage,
                                   sourceRow: sourceRow, artifactSHA256: sha256)
    } else if confidence == nil, flags == nil, sourcePage == nil, sourceRow == nil, sha256 == nil {
      self.extraction = nil
    } else {
      throw DecodingError.dataCorruptedError(forKey: .extractionMethod, in: container,
                                             debugDescription: "Extraction details without an extraction method")
    }
  }

  /// Encodes in Alpha Vantage's shape: amounts as strings, `null` for absent values.
  public func encode(to encoder: any Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    try container.encode(chamber, forKey: .chamber)
    try container.encode(politician, forKey: .politician)
    try container.encode(bioguideID, forKey: .bioguideID)
    try container.encode(politicianCanonical, forKey: .politicianCanonical)
    try container.encode(party, forKey: .party)
    try container.encode(state, forKey: .state)
    try container.encode(stateDistrict, forKey: .stateDistrict)
    try container.encode(symbol, forKey: .symbol)
    try container.encode(tickerReported, forKey: .tickerReported)
    try container.encode(tickerSource, forKey: .tickerSource)
    try container.encode(assetName, forKey: .assetName)
    try container.encode(assetTypeCode, forKey: .assetTypeCode)
    try container.encode(transactionType, forKey: .transactionType)
    try container.encode(transactionDate, forKey: .transactionDate)
    try container.encode(notificationDate, forKey: .notificationDate)
    try container.encode(amountMin.map { "\($0)" }, forKey: .amountMin)
    try container.encode(amountMax.map { "\($0)" }, forKey: .amountMax)
    try container.encode(owner, forKey: .owner)
    try container.encode(filingStatus, forKey: .filingStatus)
    try container.encode(filedDate, forKey: .filedDate)
    try container.encode(extraction?.method, forKey: .extractionMethod)
    try container.encode(extraction?.confidence, forKey: .extractionConfidence)
    try container.encode(extraction?.flags, forKey: .extractionFlags)
    try container.encode(extraction?.sourcePage, forKey: .sourcePage)
    try container.encode(extraction?.sourceRow, forKey: .sourceRow)
    try container.encode(extraction?.artifactSHA256, forKey: .extractionArtifactSHA256)
  }

  private enum CodingKeys: String, CodingKey {
    case chamber
    case politician
    case bioguideID = "bioguide_id"
    case politicianCanonical = "politician_canonical"
    case party
    case state
    case stateDistrict = "state_district"
    case symbol
    case tickerReported = "ticker_reported"
    case tickerSource = "ticker_source"
    case assetName = "asset_name"
    case assetTypeCode = "asset_type_code"
    case transactionType = "transaction_type"
    case transactionDate = "transaction_date"
    case notificationDate = "notification_date"
    case amountMin = "amount_min"
    case amountMax = "amount_max"
    case owner = "owner_code"
    case filingStatus = "filing_status"
    case filedDate = "filed_date"
    case extractionMethod = "extraction_method"
    case extractionConfidence = "extraction_confidence"
    case extractionFlags = "extraction_flags"
    case sourcePage = "source_page"
    case sourceRow = "source_row"
    case extractionArtifactSHA256 = "extraction_artifact_sha256"
  }
}
