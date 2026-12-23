// swift-tools-version:6.0

import PackageDescription

let swiftSettings: [SwiftSetting] = [
  .enableUpcomingFeature("ExistentialAny"),
  .unsafeFlags(["-warn-concurrency", "-enable-actor-data-race-checks"]),
]

let package = Package(
  name: "AlphaVantage",
  defaultLocalization: "en",
  platforms: [.iOS(.v18), .tvOS(.v18), .macOS(.v15), .watchOS(.v11), .macCatalyst(.v18), .visionOS(.v2)],
  products: [
    .library(name: "AlphaVantage", targets: ["AlphaVantage"]),
  ],
  dependencies: [
    .package(url: "https://github.com/wmalloc/HTTPRequestable.git", from: "0.80.0"),
    .package(url: "https://github.com/apple/swift-http-types.git", from: "1.8.0"),
  ],
  targets: [
    .target(name: "AlphaVantage", dependencies: ["HTTPRequestable",
                                                 .product(name: "HTTPTypes", package: "swift-http-types"),
                                                 .product(name: "HTTPTypesFoundation", package: "swift-http-types")],
            exclude: ["openapi.json", "original-openapi.yaml"], resources: [.process("Resources")], swiftSettings: swiftSettings),
    .testTarget(name: "AlphaVantageTests", dependencies: ["AlphaVantage", "HTTPRequestable",
                                                          .product(name: "MockURLProtocol", package: "HTTPRequestable"),
                                                          .product(name: "HTTPTypes", package: "swift-http-types"),
                                                          .product(name: "HTTPTypesFoundation", package: "swift-http-types")],
                resources: [.copy("TestData")]),
  ]
)
