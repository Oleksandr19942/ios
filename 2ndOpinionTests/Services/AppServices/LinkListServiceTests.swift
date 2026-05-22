//
//  LinkListServiceTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class LinkListServiceTests: XCTestCase {

    private var sut: LinkListService!

    override func setUp() async throws {
        try await super.setUp()
        sut = LinkListService()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertTrue(sut.linksByMessage.isEmpty)
        XCTAssertTrue(sut.isLoading.isEmpty)
    }

    // MARK: - setLinks Tests

    func testSetLinks_AddsLinksForMessage() {
        // Given
        let messageId = "msg-1"
        let links = ["https://example.com", "https://apple.com"]

        // When
        sut.setLinks(links, for: messageId)

        // Then
        let storedLinks = sut.linksByMessage[messageId]
        XCTAssertNotNil(storedLinks)
        XCTAssertEqual(storedLinks?.count, 2)
        XCTAssertEqual(storedLinks?.map(\.url).sorted(), ["https://apple.com", "https://example.com"])
    }

    func testSetLinks_AddsHttpsPrefix_WhenMissing() {
        // Given
        let messageId = "msg-2"
        let links = ["example.com"]

        // When
        sut.setLinks(links, for: messageId)

        // Then
        let storedLinks = sut.linksByMessage[messageId]
        XCTAssertNotNil(storedLinks)
        XCTAssertEqual(storedLinks?.first?.url, "https://example.com")
    }

    func testSetLinks_DeduplicatesLinks() {
        // Given
        let messageId = "msg-3"
        let links = ["https://example.com", "https://example.com", "https://apple.com"]

        // When
        sut.setLinks(links, for: messageId)

        // Then
        let storedLinks = sut.linksByMessage[messageId]
        XCTAssertNotNil(storedLinks)
        XCTAssertEqual(storedLinks?.count, 2)
    }

    func testSetLinks_TrimsWhitespace() {
        // Given
        let messageId = "msg-4"
        let links = ["  https://example.com  "]

        // When
        sut.setLinks(links, for: messageId)

        // Then
        let storedLinks = sut.linksByMessage[messageId]
        XCTAssertNotNil(storedLinks)
        XCTAssertEqual(storedLinks?.first?.url, "https://example.com")
    }

    func testSetLinks_HandlesMultipleMessages() {
        // Given
        let messageId1 = "msg-a"
        let messageId2 = "msg-b"
        let links1 = ["https://a.com"]
        let links2 = ["https://b.com"]

        // When
        sut.setLinks(links1, for: messageId1)
        sut.setLinks(links2, for: messageId2)

        // Then
        XCTAssertEqual(sut.linksByMessage[messageId1]?.first?.url, "https://a.com")
        XCTAssertEqual(sut.linksByMessage[messageId2]?.first?.url, "https://b.com")
    }
}
