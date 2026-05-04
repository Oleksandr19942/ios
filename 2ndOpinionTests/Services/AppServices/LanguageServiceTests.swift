//
//  LanguageServiceTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class LanguageServiceTests: XCTestCase {

    private let userDefaultsKey = "appLanguage"

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        try await super.tearDown()
    }

    // MARK: - Shared Instance Tests

    func testShared_ReturnsSameInstance() {
        let instance1 = LanguageManager.shared
        let instance2 = LanguageManager.shared
        XCTAssertTrue(instance1 === instance2)
    }

    // MARK: - displayLanguage Tests

    func testDisplayLanguage_UK_ReturnsUkrainian() {
        let sut = LanguageManager.shared
        XCTAssertEqual(sut.displayLanguage("uk"), "Українська")
        XCTAssertEqual(sut.displayLanguage("Українська"), "Українська")
    }

    func testDisplayLanguage_EN_ReturnsEnglish() {
        let sut = LanguageManager.shared
        XCTAssertEqual(sut.displayLanguage("en"), "English")
        XCTAssertEqual(sut.displayLanguage("English"), "English")
    }

    func testDisplayLanguage_Unknown_ReturnsEnglish() {
        let sut = LanguageManager.shared
        XCTAssertEqual(sut.displayLanguage("de"), "English")
        XCTAssertEqual(sut.displayLanguage("unknown"), "English")
    }

    func testDisplayLanguage_CaseInsensitive() {
        let sut = LanguageManager.shared
        XCTAssertEqual(sut.displayLanguage("UK"), "Українська")
        XCTAssertEqual(sut.displayLanguage("EN"), "English")
    }
}
