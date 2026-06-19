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

    private struct UpdateSummaryInChatResponse: Decodable {
        let updateSummaryInChat: SummeryInChat
    }
    
    // MARK: - Properties
    
    private var sut: SummaryViewModel!
    
    // MARK: - Setup & Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        sut = SummaryViewModel()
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

    // MARK: - Account / state

    func testResetForAccountSwitch_ClearsSummaries() {
        sut.allSummaries = [makeSummary(id: "summary-1")]
        sut.isFetchingChatSummaries = true

        sut.resetForAccountSwitch()

        XCTAssertTrue(sut.allSummaries.isEmpty)
        XCTAssertFalse(sut.isFetchingChatSummaries)
    }

    // MARK: - updateSummaryInChat

    func testUpdateSummaryInChat_UpdatesPublishedSummaries() async throws {
        let mockAPI = MockGraphQLAPI()
        let sut = SummaryViewModel(api: mockAPI)
        let original = makeSummary(id: "summary-1", title: "Original", chiefComplaint: "Pain")
        let updated = makeSummary(
            id: "summary-1",
            title: "Updated",
            chiefComplaint: "Updated pain",
            confidence: .high
        )
        sut.allSummaries = [original]
        sut.selectedSummary = original

        let response = UpdateSummaryInChatResponse(updateSummaryInChat: updated)
        mockAPI.setResponse(GraphQLResponse(result: .success(response)), for: UpdateSummaryInChatResponse.self)

        let result = try await sut.updateSummaryInChat(summary: original)

        XCTAssertEqual(result.title, "Updated")
        XCTAssertEqual(result.chiefComplaint, "Updated pain")
        XCTAssertEqual(result.confidence, .high)
        XCTAssertEqual(sut.allSummaries.first?.title, "Updated")
        XCTAssertEqual(sut.selectedSummary?.chiefComplaint, "Updated pain")
        XCTAssertTrue(sut.isUpdateSummary)
    }

    func testUpdateSummaryInChat_SendsConditionsInMutationVariables() async throws {
        let mockAPI = MockGraphQLAPI()
        let sut = SummaryViewModel(api: mockAPI)
        let summary = makeSummary(
            id: "summary-1",
            conditions: [
                customConditionType(
                    name: "Condition A",
                    probability: 40,
                    careTier: CareUrgencyTier.worthCheckup.rawValue,
                    overview: "Overview"
                )
            ]
        )
        mockAPI.setResponse(
            GraphQLResponse(result: .success(UpdateSummaryInChatResponse(updateSummaryInChat: summary))),
            for: UpdateSummaryInChatResponse.self
        )

        _ = try await sut.updateSummaryInChat(summary: summary)

        let newSummaryJSON = mockAPI.lastVariables?["newSummary"] as? String
        XCTAssertNotNil(newSummaryJSON)

        let data = newSummaryJSON?.data(using: .utf8)
        let payload = try XCTUnwrap(data.flatMap { try JSONSerialization.jsonObject(with: $0) as? [String: Any] })
        let conditions = payload["conditions"] as? [[String: Any]]
        XCTAssertEqual(conditions?.first?["name"] as? String, "Condition A")
        XCTAssertEqual(conditions?.first?["probability"] as? Int, 40)
        XCTAssertEqual(payload["confidence"] as? String, SummeryInChatConfidence.moderate.rawValue)
    }
}

// MARK: - Helpers

private extension SummeryViewModelTests {
    func makeSummary(
        id: String = "summary-1",
        title: String = "Title",
        chiefComplaint: String? = nil,
        confidence: SummeryInChatConfidence? = .moderate,
        conditions: [customConditionType?]? = nil
    ) -> SummeryInChat {
        SummeryInChat(
            id: id,
            chatId: "chat-1",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            title: title,
            chiefComplaint: chiefComplaint,
            confidence: confidence,
            conditions: conditions
        )
    }
}
