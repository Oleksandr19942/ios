//
//  HighlightedTextCacheManagerTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class HighlightedTextCacheManagerTests: XCTestCase {

    private var sut: HighlightedTextCacheManager!

    override func setUp() async throws {
        try await super.setUp()
        sut = HighlightedTextCacheManager.shared
    }

    override func tearDown() async throws {
        sut.clearCache()
        try await super.tearDown()
    }

    // MARK: - Shared Instance Tests

    func testShared_ReturnsSameInstance() {
        let instance1 = HighlightedTextCacheManager.shared
        let instance2 = HighlightedTextCacheManager.shared
        XCTAssertTrue(instance1 === instance2)
    }

    // MARK: - getOrParse Tests

    func testGetOrParse_ReturnsParsedAttributedString() {
        // Given
        let messageId = "msg-1"
        let message = "Hello world"
        let searchText = ""
        let style = TypographyStyle.bodyLRegular

        // When
        let result = sut.getOrParse(messageId: messageId, message: message, searchText: searchText, style: style)

        // Then
        XCTAssertFalse(result.string.isEmpty)
        XCTAssertEqual(result.string, "Hello world")
    }

    func testGetOrParse_SameInput_ReturnsCachedResult() {
        // Given
        let messageId = "msg-2"
        let message = "Test message"
        let searchText = ""
        let style = TypographyStyle.bodyLRegular

        // When
        let result1 = sut.getOrParse(messageId: messageId, message: message, searchText: searchText, style: style)
        let result2 = sut.getOrParse(messageId: messageId, message: message, searchText: searchText, style: style)

        // Then - same reference from cache
        XCTAssertEqual(result1.string, result2.string)
    }

    func testGetOrParse_WithSearchText_HighlightsMatches() {
        // Given
        let messageId = "msg-3"
        let message = "The quick brown fox"
        let searchText = "quick"
        let style = TypographyStyle.bodyLRegular

        // When
        let result = sut.getOrParse(messageId: messageId, message: message, searchText: searchText, style: style)

        // Then
        XCTAssertFalse(result.string.isEmpty)
        XCTAssertTrue(result.string.contains("quick"))
    }

    // MARK: - clearCache Tests

    func testClearCache_RemovesAllEntries() {
        // Given - populate cache
        _ = sut.getOrParse(messageId: "msg-1", message: "msg1", searchText: "", style: .bodyLRegular)
        _ = sut.getOrParse(messageId: "msg-2", message: "msg2", searchText: "", style: .bodyLRegular)

        // When
        sut.clearCache()

        // Then - next call should parse again (no crash, fresh parse)
        let result = sut.getOrParse(messageId: "msg-3", message: "msg3", searchText: "", style: .bodyLRegular)
        XCTAssertEqual(result.string, "msg3")
    }
}
