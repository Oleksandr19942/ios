//
//  SubscriptionViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class SubscriptionViewModelTests: XCTestCase {

    private let userDefaultsKey = "isPremiumUser"

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
        try await super.tearDown()
    }

    // MARK: - ProductID Tests

    func testProductID_YearlyConstant() {
        XCTAssertEqual(SubscriptionViewModel.ProductID.yearly, "com.2ndopinion.basicsubscription")
    }

    // MARK: - loadCachedStatus Tests

    func testLoadCachedStatus_WhenCachedTrue_SetsIsPremiumUser() async {
        // Given
        UserDefaults.standard.set(true, forKey: userDefaultsKey)
        let sut = SubscriptionViewModel()

        // When
        await sut.loadCachedStatus()

        // Then
        XCTAssertTrue(sut.isPremiumUser)
    }

    func testLoadCachedStatus_WhenCachedFalse_SetsIsPremiumUserFalse() async {
        // Given
        UserDefaults.standard.set(false, forKey: userDefaultsKey)
        let sut = SubscriptionViewModel()

        // When
        await sut.loadCachedStatus()

        // Then
        XCTAssertFalse(sut.isPremiumUser)
    }
}
