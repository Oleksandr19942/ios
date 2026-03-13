//
//  StyledMarkdownTests.swift
//  2ndOpinionTests
//
//  Created by Codex on 13.03.2026.
//

import XCTest
import UIKit
@testable import _ndOpinion

@MainActor
final class StyledMarkdownTests: XCTestCase {

    func testParse_RemovesMarkdownMarkersFromRenderedString() {
        let result = StyledMarkdown.parse("**Bold** and `code`", with: .bodyLRegular)

        XCTAssertEqual(result.string, "Bold and code")
    }

    func testParse_WithSearchText_HighlightsMatches() {
        let result = StyledMarkdown.parse(
            "The quick brown fox jumps quickly",
            searchText: "quick",
            with: .bodyLRegular
        )

        let quickRange = (result.string as NSString).range(of: "quick")
        let highlight = result.attribute(.backgroundColor, at: quickRange.location, effectiveRange: nil) as? UIColor

        XCTAssertEqual(highlight, UIColor.systemYellow)
    }

    func testParse_WithShortSearchText_DoesNotHighlight() {
        let result = StyledMarkdown.parse(
            "The quick brown fox",
            searchText: "qu",
            with: .bodyLRegular
        )

        let quickRange = (result.string as NSString).range(of: "quick")
        let highlight = result.attribute(.backgroundColor, at: quickRange.location, effectiveRange: nil) as? UIColor

        XCTAssertNil(highlight)
    }
}
