//
//  SummeryViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import Amplify
@testable import _ndOpinion

@MainActor
final class SummeryViewModelTests: XCTestCase {
    
    // MARK: - Properties
    
    private var sut: SummeryViewModel!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        sut = SummeryViewModel()
    }
    
    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        XCTAssertTrue(sut.allSummaries.isEmpty)
        XCTAssertFalse(sut.isLoading)
        XCTAssertFalse(sut.isFetchingChatSummaries)
        XCTAssertNil(sut.sharePDF)
        XCTAssertTrue(sut.isSubjectiveExpanded)
        XCTAssertFalse(sut.isObjectiveExpanded)
        XCTAssertFalse(sut.isAssessmentExpanded)
        XCTAssertFalse(sut.isPlanExpanded)
        XCTAssertFalse(sut.showShareSheet)
        XCTAssertEqual(sut.searchText, "")
        XCTAssertFalse(sut.isSearching)
        XCTAssertFalse(sut.isSearchActive)
        XCTAssertNil(sut.selectedSummary)
        XCTAssertFalse(sut.isShowingDetailsSheet)
        XCTAssertFalse(sut.showSummaryPopupUnavailable)
        XCTAssertFalse(sut.showSummaryPopupInformation)
    }
    
    // MARK: - parseJSON Tests
    
    func testParseJSON_ValidJSON() {
        // Given
        let jsonString = """
        {"name": "John", "age": "30", "active": true}
        """
        
        // When
        let result = sut.parseJSON(from: jsonString)
        
        // Then
        XCTAssertEqual(result["name"], "John")
        XCTAssertEqual(result["age"], "30")
        XCTAssertEqual(result["active"], "Yes")
    }
    
    func testParseJSON_InvalidJSON() {
        // Given
        let invalidJSON = "not a json"
        
        // When
        let result = sut.parseJSON(from: invalidJSON)
        
        // Then
        XCTAssertTrue(result.isEmpty)
    }
    
    func testParseJSON_NilInput() {
        // When
        let result = sut.parseJSON(from: nil)
        
        // Then
        XCTAssertTrue(result.isEmpty)
    }
    
    func testParseJSON_EmptyString() {
        // When
        let result = sut.parseJSON(from: "")
        
        // Then
        XCTAssertTrue(result.isEmpty)
    }
    
    func testParseJSON_BooleanFalseValue() {
        // Given
        let jsonString = """
        {"active": false}
        """
        
        // When
        let result = sut.parseJSON(from: jsonString)
        
        // Then
        XCTAssertEqual(result["active"], "No")
    }
    
    func testParseJSON_EmptyStringValues() {
        // Given
        let jsonString = """
        {"name": "", "age": "30"}
        """
        
        // When
        let result = sut.parseJSON(from: jsonString)
        
        // Then
        XCTAssertNil(result["name"])
        XCTAssertEqual(result["age"], "30")
    }
    
    // MARK: - hasValidData Tests
    
    func testHasValidData_ValidJSON() {
        // Given
        let jsonString = """
        {"name": "John"}
        """
        
        // When
        let result = sut.hasValidData(jsonString)
        
        // Then
        XCTAssertTrue(result)
    }
    
    func testHasValidData_EmptyJSON() {
        // Given
        let jsonString = "{}"
        
        // When
        let result = sut.hasValidData(jsonString)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testHasValidData_NilInput() {
        // When
        let result = sut.hasValidData(nil)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testHasValidData_PlainText() {
        // Given
        let plainText = "Some valid text"
        
        // When
        let result = sut.hasValidData(plainText)
        
        // Then
        XCTAssertTrue(result)
    }
    
    func testHasValidData_WhitespaceOnly() {
        // Given
        let whitespace = "   \n\t   "
        
        // When
        let result = sut.hasValidData(whitespace)
        
        // Then
        XCTAssertFalse(result)
    }
    
    // MARK: - validArray Tests
    
    func testValidArray_ValidArray() {
        // Given
        let array: [String?] = ["value1", "value2"]
        
        // When
        let result = sut.validArray(array)
        
        // Then
        XCTAssertTrue(result)
    }
    
    func testValidArray_NilArray() {
        // When
        let result = sut.validArray(nil)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testValidArray_EmptyArray() {
        // Given
        let array: [String?] = []
        
        // When
        let result = sut.validArray(array)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testValidArray_ArrayWithNilValues() {
        // Given
        let array: [String?] = [nil, nil]
        
        // When
        let result = sut.validArray(array)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testValidArray_ArrayWithEmptyStrings() {
        // Given
        let array: [String?] = ["", "   "]
        
        // When
        let result = sut.validArray(array)
        
        // Then
        XCTAssertFalse(result)
    }
    
    func testValidArray_MixedArray() {
        // Given
        let array: [String?] = [nil, "", "valid"]
        
        // When
        let result = sut.validArray(array)
        
        // Then
        XCTAssertTrue(result)
    }
    
    // MARK: - Progress Management Tests
    
    func testStartProgress_SetsProgressToOne() {
        // Given
        let testID = "test-summary-id"
        sut.prepareProgress(for: testID)
        
        // When
        sut.startProgress(for: testID, duration: 0.1)
        
        // Then
        // After starting, progress should eventually reach 1.0
        let expectation = XCTestExpectation(description: "Progress should complete")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertEqual(self.sut.progressByID[testID], 1.0)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Popup Management Tests
    
    func testHideSummaryPopups() {
        // Given
        sut.showSummaryPopupUnavailable = true
        sut.showSummaryPopupInformation = true
        
        // When
        sut.hideSummaryPopups()
        
        // Then
        XCTAssertFalse(sut.showSummaryPopupUnavailable)
        XCTAssertFalse(sut.showSummaryPopupInformation)
    }
    
    func testDismissSummaryInformationPopup() {
        // Given
        sut.showSummaryPopupInformation = true
        let key = "hasShownSummaryInfoPopup"
        UserDefaults.standard.removeObject(forKey: key)
        
        // When
        sut.dismissSummaryInformationPopup()
        
        // Then
        XCTAssertFalse(sut.showSummaryPopupInformation)
        XCTAssertTrue(UserDefaults.standard.bool(forKey: key))
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    func testShowInformationPopupOnce_FirstTime() {
        // Given
        let key = "hasShownSummaryInfoPopup"
        UserDefaults.standard.removeObject(forKey: key)
        
        // When
        sut.showInformationPopupOnce()
        
        // Then
        XCTAssertTrue(sut.showSummaryPopupInformation)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    func testShowInformationPopupOnce_AlreadyShown() {
        // Given
        let key = "hasShownSummaryInfoPopup"
        UserDefaults.standard.set(true, forKey: key)
        sut.showSummaryPopupInformation = false
        
        // When
        sut.showInformationPopupOnce()
        
        // Then
        XCTAssertFalse(sut.showSummaryPopupInformation)
        
        // Cleanup
        UserDefaults.standard.removeObject(forKey: key)
    }
    
    // MARK: - formattedDate Tests
    
    func testFormattedDate() {
        // Given
        let dateTime = Temporal.DateTime.now()
        
        // When
        let formatted = sut.formattedDate(dateTime)
        
        // Then
        XCTAssertFalse(formatted.isEmpty)
    }
}
