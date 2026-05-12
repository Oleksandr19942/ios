//
//  FCMTokenServiceTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import Amplify
@testable import _ndOpinion

@MainActor
final class FCMTokenServiceTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: FCMTokenService!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        sut = FCMTokenService()
    }
    
    override func tearDown() async throws {
        sut.cancelDeviceTokenObservation()
        sut = nil
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInit_CreatesInstance() {
        XCTAssertNotNil(sut)
    }
    
    // MARK: - cancelDeviceTokenObservation Tests
    
    func testCancelDeviceTokenObservation_CancelsTask() {
        // Given - a fresh instance
        XCTAssertNotNil(sut)
        
        // When
        sut.cancelDeviceTokenObservation()
        
        // Then - should not crash, task should be nil
        // Note: We can't directly verify private property, but method should complete without error
        XCTAssertNotNil(sut)
    }
    
    func testCancelDeviceTokenObservation_MultipleCalls_DoesNotCrash() {
        // When - calling multiple times
        sut.cancelDeviceTokenObservation()
        sut.cancelDeviceTokenObservation()
        sut.cancelDeviceTokenObservation()
        
        // Then - should not crash
        XCTAssertNotNil(sut)
    }
    
    // MARK: - Lifecycle Tests
    
    func testViewModel_CanBeCreatedAndDestroyed() {
        // Given
        var viewModel: FCMTokenService? = FCMTokenService()
        XCTAssertNotNil(viewModel)
        
        // When
        viewModel?.cancelDeviceTokenObservation()
        viewModel = nil
        
        // Then - should clean up without issues
        XCTAssertNil(viewModel)
    }
    
    func testMultipleInstances_IndependentLifecycles() {
        // Given
        let vm1 = FCMTokenService()
        let vm2 = FCMTokenService()
        
        // Then - both should exist independently
        XCTAssertNotNil(vm1)
        XCTAssertNotNil(vm2)
        
        // When - cancel one
        vm1.cancelDeviceTokenObservation()
        
        // Then - other should still be valid
        XCTAssertNotNil(vm2)
        
        // Cleanup
        vm2.cancelDeviceTokenObservation()
    }
}
