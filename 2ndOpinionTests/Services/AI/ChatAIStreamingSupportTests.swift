import XCTest
@testable import _ndOpinion

final class ChatAIStreamingSupportTests: XCTestCase {
    func testAssistantPayloadParser_ExtractsStructuredResponse() {
        let parser = ChatAIAssistantPayloadParser()
        let raw = """
        {
          "message": "Ось короткий висновок.",
          "links": ["https://example.com/a", "https://example.com/b"],
          "actions": ["createSummary"],
          "files": [{
            "path": "https://files.example.com/report.pdf",
            "informationType": "labReport",
            "fileDescription": "Blood test results",
            "structuredInformation": "Hemoglobin within normal range",
            "fileSize": "120 KB"
          }]
        }
        """

        let payload = parser.parseAssistantPayload(
            from: raw,
            outputFormatter: AIOutputFormatter()
        )

        XCTAssertEqual(payload.message, "Ось короткий висновок.")
        XCTAssertEqual(Set(payload.links ?? []), Set(["https://example.com/a", "https://example.com/b"]))
        XCTAssertEqual(payload.actions?.first?.action, .createSummary)
        XCTAssertEqual(payload.files?.first?.path, "https://files.example.com/report.pdf")
        XCTAssertEqual(payload.files?.first?.informationType, "labReport")
        XCTAssertEqual(payload.files?.first?.fileDescription, "Blood test results")
        XCTAssertEqual(payload.files?.first?.structuredInformation, "Hemoglobin within normal range")
        XCTAssertEqual(payload.files?.first?.fileSize, "120 KB")
    }

    func testAssistantPayloadParser_DoesNotExposeActionOnlyJSONAsMessage() {
        let parser = ChatAIAssistantPayloadParser()
        let raw = """
        {
          "actions": ["createSummary"]
        }
        """

        let payload = parser.parseAssistantPayload(
            from: raw,
            outputFormatter: AIOutputFormatter()
        )

        XCTAssertEqual(payload.message, "")
        XCTAssertEqual(payload.actions?.first?.action, .createSummary)
    }

    func testFileAttachmentEnrichmentManager_ResolvesMetadataByFileName() {
        let manager = ChatAIFileAttachmentEnrichmentManager(
            inputBuilder: ChatAIConversationInputBuilder(maxHistoryMessages: 12)
        )
        let resolved = manager.resolveAssistantFileMetadata(
            [
                AIAssistantFileMetadata(
                    path: nil,
                    name: "report.pdf",
                    informationType: "labReport",
                    fileDescription: "General blood panel",
                    structuredInformation: "Glucose elevated",
                    fileSize: nil
                )
            ],
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/persistent/report.pdf",
                    accessURL: "https://signed.example.com/report.pdf",
                    name: "report.pdf",
                    fileSize: "245 KB"
                )
            ]
        )

        XCTAssertEqual(resolved.count, 1)
        XCTAssertEqual(resolved.first?.path, "https://files.example.com/persistent/report.pdf")
        XCTAssertEqual(resolved.first?.informationType, "labReport")
        XCTAssertEqual(resolved.first?.fileDescription, "General blood panel")
        XCTAssertEqual(resolved.first?.structuredInformation, "Glucose elevated")
        XCTAssertEqual(resolved.first?.fileSize, "245 KB")
    }
}
