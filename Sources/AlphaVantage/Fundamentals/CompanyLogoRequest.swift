//
//  CompanyLogoRequest.swift
//

import Foundation
import HTTPRequestable

/// `COMPANY_LOGO`: PNG and SVG logo locations for a publicly traded company.
@Endpoint(queryItems: ["function": Function.companyLogo.rawValue])
public struct CompanyLogoRequest: HTTPRequestConfigurable {
  public typealias ResultType = CompanyLogo

  /// Creates a company logo request.
  ///
  /// - Parameter symbol: Company symbol, for example `IBM`.
  /// - Throws: `AlphaVantageError.invalid` if `symbol` is empty or only whitespace.
  public init(symbol: String) throws {
    let symbol = try RequestValidation.required(symbol, "symbol", for: .companyLogo)

    queryItems.append(URLQueryItem(name: "symbol", value: symbol))
  }
}
