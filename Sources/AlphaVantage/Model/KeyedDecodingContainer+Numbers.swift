//
//  KeyedDecodingContainer+Numbers.swift
//
//  Alpha Vantage sends numbers as strings ("224.4400"). These decode them strictly.
//

import Foundation

extension KeyedDecodingContainer {
	/// Decodes a number sent as a string at `key`.
	///
	/// - Throws: `DecodingError.dataCorrupted` if the value is not a number.
	func decodeDecimalString(forKey key: Key) throws -> Decimal {
		let string = try decode(String.self, forKey: key)
		guard let value = Decimal(string: string, locale: Locale(identifier: "en_US_POSIX")) else {
			throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not a number: \(string)")
		}
		return value
	}

	/// Decodes an integer sent as a string at `key`.
	///
	/// - Throws: `DecodingError.dataCorrupted` if the value is not an integer.
	func decodeInt64String(forKey key: Key) throws -> Int64 {
		let string = try decode(String.self, forKey: key)
		guard let value = Int64(string) else {
			throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "Not an integer: \(string)")
		}
		return value
	}
}
