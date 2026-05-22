//
//  NavigationServiceTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class NavigationServiceTests: XCTestCase {

    private var sut: NavigationService!

    override func setUp() async throws {
        try await super.setUp()
        sut = NavigationService()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertFalse(sut.showSettingsView)
        XCTAssertFalse(sut.showAccountView)
        XCTAssertFalse(sut.showChildProfile)
        XCTAssertEqual(sut.activeRoute, .chat)
    }

    // MARK: - Navigation State Tests

    func testShowSettingsView_CanBeSet() {
        sut.showSettingsView = true
        XCTAssertTrue(sut.showSettingsView)
    }

    func testShowAccountView_CanBeSet() {
        sut.showAccountView = true
        XCTAssertTrue(sut.showAccountView)
    }

    func testShowChildProfile_CanBeSet() {
        sut.showChildProfile = true
        XCTAssertTrue(sut.showChildProfile)
    }
    
    func testNavigate_ChangesActiveRoute() {
        sut.navigate(to: .savedMessages)
        XCTAssertEqual(sut.activeRoute, .savedMessages)
    }

    func testNavigate_SyncsChatMainSegmentIndex() {
        sut.navigate(to: .savedMessages)
        XCTAssertEqual(sut.chatMainSegmentIndex, 1)

        sut.navigate(to: .chat)
        XCTAssertEqual(sut.chatMainSegmentIndex, 0)
    }

    func testShouldShowCustomTabBar_WhenBugReportPresented_ReturnsFalse() {
        sut.isBugReportPresentedInChat = true

        XCTAssertFalse(sut.shouldShowCustomTabBar)
    }

}
