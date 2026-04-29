//
//  NavigationManagerTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class NavigationManagerTests: XCTestCase {

    private var sut: NavigationManager!

    override func setUp() async throws {
        try await super.setUp()
        sut = NavigationManager()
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

    func testShouldShowCustomTabBar_WhenBugReportPresented_ReturnsFalse() {
        sut.isBugReportPresentedInChat = true

        XCTAssertFalse(sut.shouldShowCustomTabBar)
    }

}
