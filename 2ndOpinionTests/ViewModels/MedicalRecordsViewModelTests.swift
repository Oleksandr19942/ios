//
//  MedicalRecordsViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class MedicalRecordsViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: MedicalRecordsViewModel!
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
        sut = MedicalRecordsViewModel(userViewModel: mockUserViewModel)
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
        XCTAssertTrue(sut.searchResults.isEmpty)
        XCTAssertTrue(sut.selectedMedicalRecordIds.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.showSortFilter)
        XCTAssertEqual(sut.searchText, "")
        XCTAssertFalse(sut.isSearching)
        XCTAssertFalse(sut.isSearchActive)
        XCTAssertTrue(sut.selectedAttachments.isEmpty)
        XCTAssertNil(sut.notesFilter)
        XCTAssertNil(sut.startDate)
        XCTAssertNil(sut.endDate)
        XCTAssertEqual(sut.selectedSpecialty, "")
        XCTAssertNil(sut.sortBy)
    }
    
    // MARK: - addRecordAction Tests

    func testAddRecordAction_premiumUser_returnsShowNewRecord() {
        XCTAssertEqual(sut.addRecordAction(isPremiumUser: true), .showNewRecord)
    }

    func testAddRecordAction_freeUserWithNoRecords_returnsShowNewRecord() {
        XCTAssertEqual(sut.addRecordAction(isPremiumUser: false), .showNewRecord)
    }

    func testAddRecordAction_freeUserBelowRecordLimit_returnsShowNewRecord() {
        sut.upsertRecord(MedicalRecord(id: "existing-record"))
        XCTAssertEqual(sut.addRecordAction(isPremiumUser: false), .showNewRecord)
    }

    func testAddRecordAction_freeUserAtRecordLimit_returnsShowSubscription() {
        for index in 0..<30 {
            sut.upsertRecord(MedicalRecord(id: "record-\(index)"))
        }
        XCTAssertEqual(sut.addRecordAction(isPremiumUser: false), .showSubscription)
    }

    // MARK: - toggleSelection Tests
    
    func testToggleSelection_AddRecord() {
        // Given
        let recordId = "test-record-id"
        XCTAssertTrue(sut.selectedMedicalRecordIds.isEmpty)
        
        // When
        sut.toggleSelection(for: recordId)
        
        // Then
        XCTAssertTrue(sut.selectedMedicalRecordIds.contains(recordId))
        XCTAssertEqual(sut.selectedMedicalRecordIds.count, 1)
    }
    
    func testToggleSelection_RemoveRecord() {
        // Given
        let recordId = "test-record-id"
        sut.selectedMedicalRecordIds = [recordId]
        
        // When
        sut.toggleSelection(for: recordId)
        
        // Then
        XCTAssertFalse(sut.selectedMedicalRecordIds.contains(recordId))
        XCTAssertTrue(sut.selectedMedicalRecordIds.isEmpty)
    }
    
    func testToggleSelection_MultipleRecords() {
        // Given
        let recordId1 = "record-1"
        let recordId2 = "record-2"
        
        // When
        sut.toggleSelection(for: recordId1)
        sut.toggleSelection(for: recordId2)
        
        // Then
        XCTAssertEqual(sut.selectedMedicalRecordIds.count, 2)
        XCTAssertTrue(sut.selectedMedicalRecordIds.contains(recordId1))
        XCTAssertTrue(sut.selectedMedicalRecordIds.contains(recordId2))
        
        // When - remove one
        sut.toggleSelection(for: recordId1)
        
        // Then
        XCTAssertEqual(sut.selectedMedicalRecordIds.count, 1)
        XCTAssertFalse(sut.selectedMedicalRecordIds.contains(recordId1))
        XCTAssertTrue(sut.selectedMedicalRecordIds.contains(recordId2))
    }
    
    // MARK: - hasActiveFilters Tests
    
    func testHasActiveFilters_NoFilters() {
        // Then
        XCTAssertFalse(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithSortBy() {
        // Given
        sut.sortBy = .recordDate
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithSelectedAttachments() {
        // Given
        sut.selectedAttachments = [.media]
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithNotesFilter() {
        // Given
        sut.notesFilter = true
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithStartDate() {
        // Given
        sut.startDate = Date()
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithEndDate() {
        // Given
        sut.endDate = Date()
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    func testHasActiveFilters_WithSelectedSpecialty() {
        // Given
        sut.selectedSpecialty = "Cardiology"
        
        // Then
        XCTAssertTrue(sut.hasActiveFilters)
    }
    
    // MARK: - resetFilters Tests
    
    func testResetFilters() {
        // Given
        sut.selectedAttachments = [.media, .files]
        sut.notesFilter = true
        sut.startDate = Date()
        sut.endDate = Date()
        sut.selectedSpecialty = "Cardiology"
        sut.sortBy = .recordDate
        
        // When
        sut.resetFilters()
        
        // Then
        XCTAssertTrue(sut.selectedAttachments.isEmpty)
        XCTAssertNil(sut.notesFilter)
        XCTAssertNil(sut.startDate)
        XCTAssertNil(sut.endDate)
        XCTAssertEqual(sut.selectedSpecialty, "")
        XCTAssertNil(sut.sortBy)
    }
    
    // MARK: - clearRecords Tests
    
    func testClearRecords() {
        // Given
        sut.searchText = "test"
        sut.isSearching = true
        sut.isSearchActive = true
        sut.errorMessage = "Some error"
        sut.selectedAttachments = [.media]
        sut.notesFilter = true
        sut.startDate = Date()
        sut.endDate = Date()
        sut.selectedSpecialty = "Cardiology"
        sut.sortBy = .recordDate
        
        // When
        sut.clearRecords()
        
        // Then
        XCTAssertTrue(sut.searchResults.isEmpty)
        XCTAssertEqual(sut.searchText, "")
        XCTAssertFalse(sut.isSearching)
        XCTAssertFalse(sut.isSearchActive)
        XCTAssertNil(sut.errorMessage)
        XCTAssertTrue(sut.selectedAttachments.isEmpty)
        XCTAssertNil(sut.notesFilter)
        XCTAssertNil(sut.startDate)
        XCTAssertNil(sut.endDate)
        XCTAssertEqual(sut.selectedSpecialty, "")
        XCTAssertNil(sut.sortBy)
    }
    
    // MARK: - reset Tests
    
    func testReset() {
        // Given
        sut.selectedMedicalRecordIds = ["id1", "id2"]
        sut.errorMessage = "Error"
        
        // When
        sut.reset()
        
        // Then
        XCTAssertTrue(sut.searchResults.isEmpty)
        XCTAssertTrue(sut.selectedMedicalRecordIds.isEmpty)
        XCTAssertNil(sut.errorMessage)
    }
    
    // MARK: - selectedAttachmentsText Tests
    
    func testSelectedAttachmentsText_NoSelection() {
        // Then
        XCTAssertNil(sut.selectedAttachmentsText)
    }
    
    func testSelectedAttachmentsText_OneSelection() {
        // Given
        sut.selectedAttachments = [.media]
        
        // Then
        XCTAssertEqual(sut.selectedAttachmentsText, "1")
    }
    
    func testSelectedAttachmentsText_MultipleSelections() {
        // Given
        sut.selectedAttachments = [.media, .files, .audioRecords]
        
        // Then
        XCTAssertEqual(sut.selectedAttachmentsText, "3")
    }
    
    // MARK: - notesFilterText Tests
    
    func testNotesFilterText_NoFilter() {
        // Given
        sut.notesFilter = nil
        
        // Then
        XCTAssertNil(sut.notesFilterText)
    }
    
    func testNotesFilterText_WithFilter() {
        // Given
        sut.notesFilter = true
        
        // Then
        XCTAssertEqual(sut.notesFilterText, "1")
    }
    
    func testNotesFilterText_FilterFalse() {
        // Given
        sut.notesFilter = false
        
        // Then
        XCTAssertEqual(sut.notesFilterText, "1")
    }
    
    // MARK: - selectedSpecialtyText Tests
    
    func testSelectedSpecialtyText_Empty() {
        // Given
        sut.selectedSpecialty = ""
        
        // Then
        XCTAssertNil(sut.selectedSpecialtyText)
    }
    
    func testSelectedSpecialtyText_WithValue() {
        // Given
        sut.selectedSpecialty = "Cardiology"
        
        // Then
        XCTAssertEqual(sut.selectedSpecialtyText, "Cardiology")
    }
    
    // MARK: - allRecords Tests
    
    func testAllRecords_ReturnsSearchResults() {
        // Given - searchResults is the backing store
        XCTAssertTrue(sut.allRecords.isEmpty)
        
        // Then
        XCTAssertEqual(sut.allRecords.count, sut.searchResults.count)
    }
    
    // MARK: - filesByMonth Tests
    
    func testFilesByMonth_EmptyRecords() {
        // Given
        XCTAssertTrue(sut.searchResults.isEmpty)
        
        // When
        let result = sut.filesByMonth
        
        // Then
        XCTAssertTrue(result.isEmpty)
    }
}
