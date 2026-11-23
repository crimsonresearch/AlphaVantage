@testable import AlphaVantage
import HTTPRequestable
import MockURLProtocol
import HTTPTypes
import os.log
import XCTest

private let log = Logger(subsystem: "net.crimsonresearch.AlphaVantage", category: "Tests")

final class AlphaVantageTests: XCTestCase {
	var api: AlphaVantage?
	let testIdentifier = UUID().uuidString

	override func setUpWithError() throws {
		api = .mocked(testIdentifier: testIdentifier)
	}

	override func tearDownWithError() throws {
		api = nil
	}
}
