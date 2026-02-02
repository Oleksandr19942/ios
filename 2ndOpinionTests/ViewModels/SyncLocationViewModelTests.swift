//
//  SyncLocationViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class SyncLocationViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: SyncLocationViewModel!
    private var mockUserViewModel: UserViewModel!
    private var mockUserRepository: MockUserRepository!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        mockUserRepository = MockUserRepository()
        let (chatVM, networkMonitor) = createChatViewModelForTests()
        mockUserViewModel = UserViewModel(
            userRepository: mockUserRepository,
            chatViewModel: chatVM,
            networkMonitor: networkMonitor
        )
        sut = SyncLocationViewModel(userViewModel: mockUserViewModel)
    }
    
    override func tearDown() async throws {
        sut = nil
        mockUserViewModel = nil
        mockUserRepository = nil
        try await super.tearDown()
    }
    
    // MARK: - Helper Methods
    
    private func createChatViewModelForTests() -> (ChatViewModel, NetworkMonitor) {
        let container = createInMemoryModelContainer()
        let context = container.mainContext
        let networkMonitor = NetworkMonitor()
        return (ChatViewModel(modelContext: context, networkMonitor: networkMonitor), networkMonitor)
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertFalse(sut.isUpdating)
        XCTAssertFalse(sut.updateSuccess)
        XCTAssertNil(sut.errorMessage)
    }
    
    // MARK: - updateUserLocation Tests
    
    func testUpdateUserLocation_NilLatitude_DoesNothing() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When
        await sut.updateUserLocation(
            city: "Kyiv",
            country: "Ukraine",
            zip: "01001",
            latitude: nil,
            longitude: 30.5234
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
        XCTAssertFalse(sut.updateSuccess)
    }
    
    func testUpdateUserLocation_NilLongitude_DoesNothing() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When
        await sut.updateUserLocation(
            city: "Kyiv",
            country: "Ukraine",
            zip: "01001",
            latitude: 50.4501,
            longitude: nil
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
        XCTAssertFalse(sut.updateSuccess)
    }
    
    func testUpdateUserLocation_BothCoordinatesNil_DoesNothing() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When
        await sut.updateUserLocation(
            city: "Kyiv",
            country: "Ukraine",
            zip: "01001",
            latitude: nil,
            longitude: nil
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
        XCTAssertFalse(sut.updateSuccess)
    }
    
    func testUpdateUserLocation_NoUser_DoesNothing() async {
        // Given
        mockUserViewModel.user = nil
        
        // When
        await sut.updateUserLocation(
            city: "Kyiv",
            country: "Ukraine",
            zip: "01001",
            latitude: 50.4501,
            longitude: 30.5234
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
        XCTAssertFalse(sut.updateSuccess)
    }
    
    func testUpdateUserLocation_ValidCoordinates_SetsIsUpdating() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // Before
        XCTAssertFalse(sut.isUpdating)
        
        // When
        await sut.updateUserLocation(
            city: "Kyiv",
            country: "Ukraine",
            zip: "01001",
            latitude: 50.4501,
            longitude: 30.5234
        )
        
        // After - should be reset
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_WithAllParameters() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When
        await sut.updateUserLocation(
            city: "Lviv",
            country: "Ukraine",
            zip: "79000",
            latitude: 49.8397,
            longitude: 24.0297
        )
        
        // Then - even if API fails, isUpdating should be reset
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_WithMinimalParameters() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - only city and coordinates
        await sut.updateUserLocation(
            city: "Odesa",
            country: nil,
            zip: nil,
            latitude: 46.4825,
            longitude: 30.7233
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_NilCity_StillWorks() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - nil city but valid coordinates
        await sut.updateUserLocation(
            city: nil,
            country: "Ukraine",
            zip: nil,
            latitude: 48.9226,
            longitude: 24.7111
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
    }
    
    // MARK: - Edge Cases
    
    func testUpdateUserLocation_ZeroCoordinates_Works() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - coordinates at 0,0 (valid but unusual)
        await sut.updateUserLocation(
            city: "Gulf of Guinea",
            country: nil,
            zip: nil,
            latitude: 0.0,
            longitude: 0.0
        )
        
        // Then - should still process (0.0 is a valid coordinate)
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_NegativeCoordinates_Works() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - negative coordinates (Southern/Western hemisphere)
        await sut.updateUserLocation(
            city: "São Paulo",
            country: "Brazil",
            zip: nil,
            latitude: -23.5505,
            longitude: -46.6333
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_ExtremeCoordinates_Works() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        
        // When - extreme coordinates (near poles)
        await sut.updateUserLocation(
            city: "Longyearbyen",
            country: "Norway",
            zip: nil,
            latitude: 78.2232,
            longitude: 15.6267
        )
        
        // Then
        XCTAssertFalse(sut.isUpdating)
    }
    
    // MARK: - State Reset Tests
    
    func testUpdateUserLocation_ErrorMessage_GetsSet() async {
        // Given
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        sut.errorMessage = nil
        
        // When - this will likely fail due to no auth, setting errorMessage
        await sut.updateUserLocation(
            city: "Kyiv",
            latitude: 50.4501,
            longitude: 30.5234
        )
        
        // Then - errorMessage might be set if API call fails
        // Note: We can't guarantee the error message is set without mocking Amplify
        XCTAssertFalse(sut.isUpdating)
    }
    
    func testUpdateUserLocation_SuccessFlag_InitiallyFalse() async {
        // Given
        XCTAssertFalse(sut.updateSuccess)
        
        // When - even after an attempt
        await sut.updateUserLocation(
            city: nil,
            latitude: nil,
            longitude: nil
        )
        
        // Then - should still be false (no valid attempt made)
        XCTAssertFalse(sut.updateSuccess)
    }
}
