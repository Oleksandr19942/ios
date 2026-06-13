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
            "path": "public/users/user-1/chats/chat-1/files/report.pdf",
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
        XCTAssertEqual(payload.files?.first?.path, "public/users/user-1/chats/chat-1/files/report.pdf")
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

    func testFileAttachmentEnrichmentManager_ResolvesMetadataByStorageKeyAndFileName() {
        let manager = ChatAIFileAttachmentEnrichmentManager()
        let storageKey = "public/users/user-1/chats/chat-1/files/report.pdf"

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
                    persistentPath: storageKey,
                    accessURL: "https://signed.example.com/report.pdf?X-Amz-Signature=abc",
                    name: "report.pdf",
                    fileSize: "245 KB"
                )
            ]
        )

        XCTAssertEqual(resolved.count, 1)
        XCTAssertEqual(resolved.first?.path, storageKey)
        XCTAssertEqual(resolved.first?.informationType, "labReport")
        XCTAssertEqual(resolved.first?.fileDescription, "General blood panel")
        XCTAssertEqual(resolved.first?.structuredInformation, "Glucose elevated")
        XCTAssertEqual(resolved.first?.fileSize, "245 KB")
    }
}
