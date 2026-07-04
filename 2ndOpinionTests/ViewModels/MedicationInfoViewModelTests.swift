//
//  MedicationInfoViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class MedicationInfoViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: MedicationInfoViewModel!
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
        sut = MedicationInfoViewModel(userViewModel: mockUserViewModel)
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
        XCTAssertFalse(sut.isUploadingImage)
        XCTAssertNil(sut.medicationInfo)
        XCTAssertTrue(sut.medicationInfoList.isEmpty)
        XCTAssertEqual(sut.viewMode, .create)
        XCTAssertNil(sut.imageURL)
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isLoadingFetchInfo)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNil(sut.nextToken)
        XCTAssertFalse(sut.showCamera)
        XCTAssertFalse(sut.showPhotoPicker)
        XCTAssertFalse(sut.showNewMedication)
        XCTAssertFalse(sut.showDatePicker)
        XCTAssertFalse(sut.showUploadMenu)
        XCTAssertEqual(sut.name, "")
        XCTAssertEqual(sut.strength, "")
        XCTAssertEqual(sut.unit, "")
        XCTAssertEqual(sut.form, "")
        XCTAssertEqual(sut.frequency, "")
        XCTAssertEqual(sut.duration, "")
    }
    
    // MARK: - isFormValid Tests
    
    func testIsFormValid_AllFieldsFilled() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertTrue(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyName() {
        // Given
        sut.name = ""
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_WhitespaceOnlyName() {
        // Given
        sut.name = "   "
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyStrength() {
        // Given
        sut.name = "Aspirin"
        sut.strength = ""
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyUnit() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = ""
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyForm() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = ""
        sut.frequency = "Daily"
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyFrequency() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = ""
        sut.duration = "30 days"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    func testIsFormValid_EmptyDuration() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = ""
        
        // Then
        XCTAssertFalse(sut.isFormValid)
    }
    
    // MARK: - isReadOnly Tests
    
    func testIsReadOnly_ViewMode() {
        // Given
        sut.viewMode = .view
        
        // Then
        XCTAssertTrue(sut.isReadOnly)
    }
    
    func testIsReadOnly_CreateMode() {
        // Given
        sut.viewMode = .create
        
        // Then
        XCTAssertFalse(sut.isReadOnly)
    }
    
    func testIsReadOnly_EditMode() {
        // Given
        sut.viewMode = .edit
        
        // Then
        XCTAssertFalse(sut.isReadOnly)
    }
    
    // MARK: - resetFields Tests
    
    func testResetFields() {
        // Given
        sut.name = "Aspirin"
        sut.strength = "100"
        sut.unit = "mg"
        sut.form = "Tablet"
        sut.frequency = "Daily"
        sut.duration = "30 days"
        sut.imageURL = "https://example.com/image.jpg"
        
        // When
        sut.resetFields()
        
        // Then
        XCTAssertNil(sut.medicationInfo)
        XCTAssertNil(sut.imageURL)
        XCTAssertEqual(sut.name, "")
        XCTAssertEqual(sut.strength, "")
        XCTAssertEqual(sut.unit, "")
        XCTAssertEqual(sut.form, "")
        XCTAssertEqual(sut.frequency, "")
        XCTAssertEqual(sut.duration, "")
    }
    
    // MARK: - hasUnsavedChanges Tests (Create Mode)
    
    func testHasUnsavedChanges_CreateMode_NameFilled() {
        // Given
        sut.viewMode = .create
        sut.name = "Aspirin"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_StrengthFilled() {
        // Given
        sut.viewMode = .create
        sut.strength = "100"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_UnitFilled() {
        // Given
        sut.viewMode = .create
        sut.unit = "mg"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_FormFilled() {
        // Given
        sut.viewMode = .create
        sut.form = "Tablet"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_FrequencyFilled() {
        // Given
        sut.viewMode = .create
        sut.frequency = "Daily"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_DurationFilled() {
        // Given
        sut.viewMode = .create
        sut.duration = "30 days"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }
    
    func testHasUnsavedChanges_CreateMode_ImageURLFilled() {
        // Given
        sut.viewMode = .create
        sut.imageURL = "https://example.com/image.jpg"
        
        // Then
        XCTAssertTrue(sut.hasUnsavedChanges())
    }

    // MARK: - hasUnsavedChanges Tests (Edit Mode)

    func testHasUnsavedChanges_EditMode_NoChanges() {
        let medication = Medication(
            userId: "user-1",
            name: "Aspirin",
            strength: "100",
            unit: "mg",
            form: "Tablet",
            duration: "30 days",
            frequency: "Daily",
            startDate: Temporal.DateTime(Date())
        )

        sut.openMedication(medication, mode: .edit)

        XCTAssertFalse(sut.hasUnsavedChanges())
    }

    func testHasUnsavedChanges_EditMode_StartDateChanged() {
        let initialDate = Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 1))!
        let updatedDate = Calendar.current.date(from: DateComponents(year: 2025, month: 2, day: 1))!

        let medication = Medication(
            userId: "user-1",
            name: "Aspirin",
            strength: "100",
            unit: "mg",
            form: "Tablet",
            duration: "30 days",
            frequency: "Daily",
            startDate: Temporal.DateTime(initialDate)
        )

        sut.openMedication(medication, mode: .edit)
        sut.startDate = updatedDate

        XCTAssertTrue(sut.hasUnsavedChanges())
    }

    func testHasUnsavedChanges_EditMode_StartDateSameDay() {
        let initialDate = Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 1, hour: 9))!
        let sameDayDate = Calendar.current.date(from: DateComponents(year: 2025, month: 1, day: 1, hour: 18))!

        let medication = Medication(
            userId: "user-1",
            name: "Aspirin",
            strength: "100",
            unit: "mg",
            form: "Tablet",
            duration: "30 days",
            frequency: "Daily",
            startDate: Temporal.DateTime(initialDate)
        )

        sut.openMedication(medication, mode: .edit)
        sut.startDate = sameDayDate

        XCTAssertFalse(sut.hasUnsavedChanges())
    }
    
    // MARK: - hideDatePicker Tests
    
    func testHideDatePicker_WhenVisible() {
        // Given
        sut.showDatePicker = true
        
        // When
        sut.hideDatePicker()
        
        // Then
        XCTAssertFalse(sut.showDatePicker)
    }
    
    func testHideDatePicker_WhenAlreadyHidden() {
        // Given
        sut.showDatePicker = false
        
        // When
        sut.hideDatePicker()
        
        // Then
        XCTAssertFalse(sut.showDatePicker)
    }
    
    // MARK: - createNewMedication Tests
    
    func testCreateNewMedication() {
        // Given
        sut.viewMode = .view
        sut.name = "Some medication"
        sut.showNewMedication = false
        
        // When
        sut.createNewMedication()
        
        // Then
        XCTAssertEqual(sut.viewMode, .create)
        XCTAssertNil(sut.medicationInfo)
        XCTAssertEqual(sut.name, "")
        XCTAssertTrue(sut.showNewMedication)
    }
    
    // MARK: - MedicationViewMode Tests
    
    func testMedicationViewMode_Create() {
        XCTAssertEqual(MedicationViewMode.create, .create)
    }
    
    func testMedicationViewMode_View() {
        XCTAssertEqual(MedicationViewMode.view, .view)
    }
    
    func testMedicationViewMode_Edit() {
        XCTAssertEqual(MedicationViewMode.edit, .edit)
    }
}
