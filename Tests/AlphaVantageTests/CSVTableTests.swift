//
//  CSVTableTests.swift
//
//  The CSV parser used by LISTING_STATUS, EARNINGS_CALENDAR and IPO_CALENDAR.
//

@testable import AlphaVantage
import Foundation
import Testing

struct CSVTableTests {
  private func table(_ text: String, columns: [String] = ["a", "b"]) throws -> CSVTable {
    try CSVTable(data: Data(text.utf8), requiredColumns: columns)
  }

  private func fields(_ table: CSVTable) throws -> [[String]] {
    try table.rows.map { row in try table.columns.map { try row.string($0) } }
  }

  @Test(arguments: ["a,b\r\n1,2\r\n3,4\r\n", "a,b\n1,2\n3,4\n", "a,b\n1,2\n3,4", "a,b\r\n1,2\r\n\r\n3,4\r\n\r\n"])
  func parsesLineEndings(text: String) throws {
    #expect(try fields(table(text)) == [["1", "2"], ["3", "4"]])
  }

  @Test func parsesQuotedFields() throws {
    let text = "a,b\r\n\"BXP, Inc.\",x\r\n\"say \"\"hi\"\"\",\"line\nbreak\"\r\n\"\",\r\n"
    #expect(try fields(table(text)) == [["BXP, Inc.", "x"], ["say \"hi\"", "line\nbreak"], ["", ""]])
  }

  @Test func keepsSpacesAndNonASCII() throws {
    #expect(try fields(table("a,b\n TRUST ,Société Générale\n")) == [[" TRUST ", "Société Générale"]])
  }

  @Test func looksUpColumnsByNameInAnyOrder() throws {
    let csv = try table("b,a\n2,1\n")
    #expect(try csv.rows[0].string("a") == "1")
    #expect(try csv.rows[0].string("b") == "2")
  }

  @Test func emptyAndNullAreUnavailable() throws {
    let row = try table("a,b\n,null\n").rows[0]
    #expect(try row.available("a") == nil)
    #expect(try row.available("b") == nil)
    #expect(throws: DecodingError.self) { try row.required("a") { $0 } }
  }

  @Test func headerOnlyIsEmpty() throws {
    #expect(try table("a,b\r\n").rows.isEmpty)
  }

  @Test(arguments: ["", "a\n1\n", "{}", "a,b\n1,2,3\n", "a,b\n1\n", "a,b\n\"1,2\n"])
  func malformedBodiesFail(text: String) {
    #expect(throws: DecodingError.self) { try table(text) }
  }

  @Test func nonUTF8Fails() {
    #expect(throws: DecodingError.self) { try CSVTable(data: Data([0x61, 0x2C, 0x62, 0x0A, 0xFF, 0x2C, 0x31]), requiredColumns: []) }
  }

  @Test(arguments: ["symbol,name,ipoDate,priceRangeLow,priceRangeHigh,currency,exchange\r\nI,n,f,o,r,m,a\r\n",
                    "symbol,name,reportDate,fiscalDateEnding,estimate,currency,timeOfTheDay\nI,n,f,o,r,m,a\n",
                    "a,b,c,d\nN,o,t,e\n"])
  func garbledInformationNoticeThrowsInformation(text: String) {
    #expect {
      try CSVTable(data: Data(text.utf8), requiredColumns: [])
    } throws: { error in
      if case AlphaVantageError.information = error { true } else { false }
    }
  }

  @Test func garbledErrorNoticeThrowsErrorMessage() {
    #expect {
      try CSVTable(data: Data("a,b,c,d,e\nE,r,r,o,r\n".utf8), requiredColumns: [])
    } throws: { error in
      if case AlphaVantageError.errorMessage = error { true } else { false }
    }
  }

  @Test func singleLetterDataIsNotANotice() throws {
    #expect(try fields(table("a,b\nX,Y\n")) == [["X", "Y"]])
  }

  @Test func jsonNoticeThrowsWithItsMessage() {
    #expect {
      try table(#"{"Information": "Rate limited"}"#)
    } throws: { error in
      if case AlphaVantageError.information("Rate limited") = error { true } else { false }
    }
  }
}
