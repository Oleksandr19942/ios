//
//  SoapDetailsServiceTests.swift
//  2ndOpinionTests
//
//  Created by AI Assistant on 04.02.2026.
//

import XCTest
import Amplify
@testable import _ndOpinion

@MainActor
final class SoapDetailsServiceTests: XCTestCase {
    private var mockAPI: MockGraphQLAPI!
    private var summeryVM: SummeryViewModel!

    override func setUp() async throws {
        try await super.setUp()
        mockAPI = MockGraphQLAPI()
        summeryVM = SummeryViewModel(api: mockAPI)
    }

    override func tearDown() async throws {
        summeryVM = nil
        mockAPI = nil
        try await super.tearDown()
    }

    func testJsonToEditableText_EmptyJsonReturnsEmpty() {
        let manager = makeManager()

        XCTAssertEqual(manager.jsonToEditableText("{}"), "")
        XCTAssertEqual(manager.jsonToEditableText(""), "")
        XCTAssertEqual(manager.jsonToEditableText(nil), "")
    }

    func testEditableTextToJSON_ReturnsStructuredJson() {
        let manager = makeManager()

        let text = "smoking: Never\nsleep: Good"
        let json = manager.editableTextToJSON(text, fallback: nil)
        let data = json?.data(using: .utf8)
        let parsed = (try? JSONSerialization.jsonObject(with: data ?? Data())) as? [String: String]

        XCTAssertEqual(parsed?["smoking"], "Never")
        XCTAssertEqual(parsed?["sleep"], "Good")
    }

    func testNormalizeOptionalArray_RemovesEmptyEntries() {
        let manager = makeManager()

        let normalized = manager.normalizeOptionalArray(["", "  ", "Value", nil])
        XCTAssertEqual(normalized?.compactMap { $0 }, ["Value"])
    }

    func testCurrentSummary_PrefersUpdatedSummaryFromAllSummaries() {
        let summary = makeSummary(id: "summary-1", title: "Original")
        let updated = makeSummary(id: "summary-1", title: "Updated from allSummaries")
        summeryVM.allSummaries = [updated]
        summeryVM.selectedSummary = makeSummary(id: "summary-1", title: "Selected")

        let manager = makeManager(summary: summary)

        XCTAssertEqual(manager.currentSummary.title, "Updated from allSummaries")
    }

    func testCurrentSummary_FallsBackToSelectedSummary() {
        let summary = makeSummary(id: "summary-1", title: "Original")
        let selected = makeSummary(id: "summary-1", title: "Selected")
        summeryVM.selectedSummary = selected

        let manager = makeManager(summary: summary)

        XCTAssertEqual(manager.currentSummary.title, "Selected")
    }

    func testCurrentSummary_FallsBackToInitialSummaryWhenNoOverridesExist() {
        let summary = makeSummary(id: "summary-1", title: "Original")
        summeryVM.allSummaries = [makeSummary(id: "another-id", title: "Other")]
        summeryVM.selectedSummary = makeSummary(id: "another-id", title: "Selected Other")

        let manager = makeManager(summary: summary)

        XCTAssertEqual(manager.currentSummary.title, "Original")
    }

    func testHandleEditTap_EnteringEditModeSeedsEditingState() {
        let summary = makeSummary(
            title: "SOAP",
            onset: "sudden, 2026-02-01",
            locations: "Head",
            sensation: "Sharp"
        )
        let manager = makeManager(summary: summary)

        manager.handleEditTap()

        XCTAssertTrue(manager.isEditingSummary)
        XCTAssertEqual(manager.editingSummary?.id, summary.id)
        XCTAssertEqual(manager.baselineEditingSummary?.id, summary.id)
        XCTAssertEqual(manager.editingLocationOptionKeys, Set(["Head"]))
        XCTAssertEqual(manager.editingSensationOptionKeys, Set(["Sharp"]))
        XCTAssertEqual(manager.editingOnsetOptionKeys, Set(["sudden"]))
        XCTAssertEqual(manager.editingOnsetDateString, "2026-02-01")
    }

    func testCancelEditing_ResetsEditingState() {
        let summary = makeSummary(onset: "gradual, 2026-01-10", locations: "Back", sensation: "Dull")
        let manager = makeManager(summary: summary)
        manager.handleEditTap()
        manager.showUnsavedChangesModal = true

        manager.cancelEditing()

        XCTAssertFalse(manager.isEditingSummary)
        XCTAssertNil(manager.editingSummary)
        XCTAssertNil(manager.baselineEditingSummary)
        XCTAssertTrue(manager.editingLocationOptionKeys.isEmpty)
        XCTAssertTrue(manager.editingSensationOptionKeys.isEmpty)
        XCTAssertTrue(manager.editingOnsetOptionKeys.isEmpty)
        XCTAssertNil(manager.editingOnsetDateString)
        XCTAssertFalse(manager.showUnsavedChangesModal)
    }

    func testCurrentOnsetString_JoinsSortedOptionsAndDate() {
        let manager = makeManager()
        manager.editingOnsetOptionKeys = ["sudden", "intermittent"]
        manager.editingOnsetDateString = "2026-03-10"

        XCTAssertEqual(manager.currentOnsetString, "intermittent,sudden,2026-03-10")
    }

    func testHasUnsavedChanges_IgnoresWhitespaceOnlyDifferences() {
        let summary = makeSummary(
            chiefComplaint: "Pain",
            onset: "sudden,2026-02-01",
            additionalComments: ["Note"]
        )
        let manager = makeManager(summary: summary)
        manager.handleEditTap()
        manager.updateEditingSummary { editing in
            editing.chiefComplaint = "  Pain  "
            editing.additionalComments = [" Note ", nil]
        }

        XCTAssertFalse(manager.hasUnsavedChanges)
    }

    func testHasUnsavedChanges_ReturnsTrueForActualFieldChange() {
        let summary = makeSummary(chiefComplaint: "Pain", heartRate: "80")
        let manager = makeManager(summary: summary)
        manager.handleEditTap()
        manager.updateEditingSummary { editing in
            editing.heartRate = "95"
        }

        XCTAssertTrue(manager.hasUnsavedChanges)
    }

    func testParseJSON_ConvertsBoolAndIgnoresEmptyStrings() {
        let manager = makeManager()

        let parsed = manager.parseJSON(from: #"{"smoking":false,"sleep":"Good","empty":""}"#)

        XCTAssertEqual(parsed["smoking"], "No")
        XCTAssertEqual(parsed["sleep"], "Good")
        XCTAssertNil(parsed["empty"])
    }

    func testEditableTextToJSON_ReturnsRawTextWhenFormatIsNotKeyValue() {
        let manager = makeManager()

        XCTAssertEqual(manager.editableTextToJSON("free text", fallback: nil), "free text")
    }

    func testEditableTextToJSON_ReturnsFallbackWhenNoValidKeysWereParsed() {
        let manager = makeManager()

        XCTAssertEqual(
            manager.editableTextToJSON(" : value ", fallback: #"{"old":"value"}"#),
            #"{"old":"value"}"#
        )
    }

    func testHasInfoSections_ReflectAvailableData() {
        let summary = makeSummary(
            patientName: "Oleksandr",
            additionalComments: ["Comment"],
            primaryDiagnosis: "Migraine",
            safety: ["Return if worse"]
        )
        let manager = makeManager(summary: summary)

        XCTAssertTrue(manager.hasPatientInfo(summary))
        XCTAssertTrue(manager.hasSubjectiveInfo(summary))
        XCTAssertTrue(manager.hasAssessmentInfo(summary))
        XCTAssertTrue(manager.hasPlanInfo(summary))
    }

    func testHasValidData_ReturnsTrueForBooleanJSONAndFalseForEmptyObject() {
        let manager = makeManager()

        XCTAssertTrue(manager.hasValidData(#"{"flag":true}"#))
        XCTAssertFalse(manager.hasValidData("{}"))
    }
}

// MARK: - Helpers
private extension SoapDetailsServiceTests {
    func makeManager(summary: SummeryInChat? = nil) -> SoapDetailsManager {
        SoapDetailsManager(summery: summary ?? makeSummary(), summeryViewModel: summeryVM)
    }

    func makeSummary(
        id: String = "summary-1",
        title: String = "Title",
        patientName: String? = nil,
        chiefComplaint: String? = nil,
        onset: String? = nil,
        locations: String? = nil,
        sensation: String? = nil,
        heartRate: String? = nil,
        additionalComments: [String?]? = nil,
        primaryDiagnosis: String? = nil,
        safety: [String?]? = nil
    ) -> SummeryInChat {
        SummeryInChat(
            id: id,
            chatId: "chat-1",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            title: title,
            patientName: patientName,
            chiefComplaint: chiefComplaint,
            onset: onset,
            locations: locations,
            sensaion: sensation,
            medications: [],
            socialHistory: "{}",
            additionalComments: additionalComments,
            heartRate: heartRate,
            primaryDiagnosis: primaryDiagnosis,
            safety: safety
        )
    }

    func parseJSON(_ json: String?) -> [String: Any]? {
        guard let json, let data = json.data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}
