//
//  PoliticianMetadataRequest.swift
//

import Foundation
import HTTPRequestable

/// `POLITICIAN_METADATA`: every member of the US Congress Alpha Vantage tracks, with their terms.
@Endpoint(queryItems: ["function": Function.politicianMetadata.rawValue])
public struct PoliticianMetadataRequest: HTTPRequestConfigurable {
  public typealias ResultType = [Politician]

  /// Creates a politician metadata request.
  public init() {}

  public var responseDataTransformer: Transformer<Data, ResultType> {
    { data in try JSONDecoder().decode(Response.self, from: data).politicians }
  }

  private struct Response: Decodable {
    let politicians: [Politician]
  }
}
