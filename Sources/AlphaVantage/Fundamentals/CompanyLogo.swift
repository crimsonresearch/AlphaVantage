//
//  CompanyLogo.swift
//

import Foundation

/// Where to download a company's logo, from `COMPANY_LOGO`.
///
/// The images are on Alpha Vantage's CDN, not the API host, and don't need an API key.
public struct CompanyLogo: Codable, Hashable, Sendable {
  /// Company symbol.
  public let symbol: String
  /// Logo as a PNG image.
  public let pngURL: URL
  /// Logo as an SVG image.
  public let svgURL: URL

  /// Creates a company logo.
  ///
  /// - Parameters:
  ///   - symbol: Company symbol.
  ///   - pngURL: Location of the PNG image.
  ///   - svgURL: Location of the SVG image.
  public init(symbol: String, pngURL: URL, svgURL: URL) {
    self.symbol = symbol
    self.pngURL = pngURL
    self.svgURL = svgURL
  }

  /// Decodes a response.
  ///
  /// - Throws: `DecodingError` if a field is missing or a logo location is not an `https` URL.
  public init(from decoder: any Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    func url(_ key: CodingKeys) throws -> URL {
      let string = try container.decode(String.self, forKey: key)
      guard let url = URL(string: string), url.scheme?.lowercased() == "https", url.host?.isEmpty == false else {
        throw DecodingError.dataCorruptedError(forKey: key, in: container, debugDescription: "Not an https URL: \(string)")
      }
      return url
    }
    self.symbol = try container.decode(String.self, forKey: .symbol)
    self.pngURL = try url(.pngURL)
    self.svgURL = try url(.svgURL)
  }

  private enum CodingKeys: String, CodingKey {
    case symbol
    case pngURL = "logo_url_png"
    case svgURL = "logo_url_svg"
  }
}
