//
//  SoapDetailsManagerTests.swift
//  2ndOpinionTests
//
//  Created by AI Assistant on 04.02.2026.
//

import XCTest
import Amplify
@testable import _ndOpinion

@MainActor
final class SoapDetailsManagerTests: XCTestCase {
    private var mockAPI: MockGraphQLAPI!

    override func setUp() async throws {
        try await super.setUp()
        mockAPI = MockGraphQLAPI()
    }

    override func tearDown() async throws {
        mockAPI = nil
        try await super.tearDown()
    }

    func testSyncEditingSummaryIfNeeded_CreatesEditableCopy() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)

        manager.isEditingSummary = false
        manager.syncEditingSummaryIfNeeded()

        XCTAssertNotNil(manager.editingSummary)
        XCTAssertEqual(manager.editingSummary?.id, summary.id)
    }

    func testBindingInt_UpdatesEditingSummary() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)
        manager.editingSummary = summary

        let binding = manager.bindingInt(\.patientAge)
        binding.wrappedValue = "42"

        XCTAssertEqual(manager.editingSummary?.patientAge, 42)
    }

    func testBindingArray_UpdatesEditingSummary() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)
        manager.editingSummary = summary

        let binding = manager.bindingArray(\.medications)
        binding.wrappedValue = "Aspirin\nMetformin"

        XCTAssertEqual(manager.editingSummary?.medications?.compactMap { $0 }, ["Aspirin", "Metformin"])
    }

    func testJsonToEditableText_EmptyJsonReturnsEmpty() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)

        XCTAssertEqual(manager.jsonToEditableText("{}"), "")
        XCTAssertEqual(manager.jsonToEditableText(""), "")
        XCTAssertEqual(manager.jsonToEditableText(nil), "")
    }

    func testEditableTextToJSON_ReturnsStructuredJson() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)

        let text = "smoking: Never\nsleep: Good"
        let json = manager.editableTextToJSON(text, fallback: nil)
        let data = json?.data(using: .utf8)
        let parsed = (try? JSONSerialization.jsonObject(with: data ?? Data())) as? [String: String]

        XCTAssertEqual(parsed?["smoking"], "Never")
        XCTAssertEqual(parsed?["sleep"], "Good")
    }

    func testNormalizeOptionalArray_RemovesEmptyEntries() {
        let summary = makeSummary()
        let summeryVM = SummeryViewModel(api: mockAPI)
        let manager = SoapDetailsManager(summery: summary, summeryViewModel: summeryVM)

        let normalized = manager.normalizeOptionalArray(["", "  ", "Value", nil])
        XCTAssertEqual(normalized?.compactMap { $0 }, ["Value"])
    }
}

// MARK: - Helpers
private extension SoapDetailsManagerTests {
    func makeSummary(id: String = "summary-1", title: String = "Title") -> SummeryInChat {
        SummeryInChat(
            id: id,
            chatId: "chat-1",
            from: Temporal.DateTime.now(),
            to: Temporal.DateTime.now(),
            title: title,
            medications: [], socialHistory: "{}"
        )
    }

    func parseJSON(_ json: String?) -> [String: Any]? {
        guard let json, let data = json.data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}
