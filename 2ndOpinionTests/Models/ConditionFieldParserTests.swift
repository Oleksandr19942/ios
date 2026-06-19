//
//  ConditionFieldParserTests.swift
//  2ndOpinionTests
//

import XCTest
@testable import _ndOpinion

final class ConditionFieldParserTests: XCTestCase {
    func testParseDiagnosis_extractsParagraphAndTestsFromJSON() {
        let raw = """
        {"paragraph":"Diagnosis is typically made in an emergency setting.","tests":[{"name":"AMA blood test","purpose":"Helps confirm PBC."}]}
        """

        let parsed = ConditionFieldParser.parseDiagnosis(raw)

        XCTAssertEqual(parsed.intro, "Diagnosis is typically made in an emergency setting.")
        XCTAssertEqual(parsed.assessments.count, 1)
        XCTAssertEqual(parsed.assessments.first?.title, "AMA blood test")
        XCTAssertEqual(parsed.assessments.first?.subtitle, "Helps confirm PBC.")
    }

    func testParseDiagnosis_returnsPlainTextWhenNotJSON() {
        let parsed = ConditionFieldParser.parseDiagnosis("Diagnosis usually starts with thyroid blood tests.")

        XCTAssertEqual(parsed.intro, "Diagnosis usually starts with thyroid blood tests.")
        XCTAssertTrue(parsed.assessments.isEmpty)
    }

    func testParseText_extractsParagraphFromJSON() {
        let parsed = ConditionFieldParser.parseText("{\"paragraph\":\"Restlessness and poor sleep.\"}")

        XCTAssertEqual(parsed, "Restlessness and poor sleep.")
    }
}
