//
//  WebsiteServiceTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class WebsiteServiceTests: XCTestCase {

    private var sut: WebsiteManager!

    override func setUp() async throws {
        try await super.setUp()
        sut = WebsiteManager()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertNil(sut.selectedURL)
        XCTAssertFalse(sut.isShowingSheet)
    }

    // MARK: - openWebsite Tests

    func testOpenWebsite_ValidURL_SetsSelectedURLAndShowsSheet() {
        // Given
        let urlString = "https://example.com"

        // When
        sut.openWebsite(urlString)

        // Then
        XCTAssertEqual(sut.selectedURL, URL(string: urlString))
        XCTAssertTrue(sut.isShowingSheet)
    }

    func testOpenWebsite_EmptyString_DoesNotChangeState() {
        // When
        sut.openWebsite("")

        // Then
        XCTAssertNil(sut.selectedURL)
        XCTAssertFalse(sut.isShowingSheet)
    }

    // MARK: - openLink Tests

    func testOpenLink_ValidURL_SetsSelectedURLAndShowsSheet() {
        // Given
        let url = URL(string: "https://apple.com")!

        // When
        sut.openLink(url)

        // Then
        XCTAssertEqual(sut.selectedURL, url)
        XCTAssertTrue(sut.isShowingSheet)
    }
}
