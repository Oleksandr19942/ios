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

    func testConversationInputBuilder_EmbedsPDFDocumentsInMainTurn() {
        let builder = ChatAIConversationInputBuilder(maxHistoryMessages: 12)
        let pdfData = Data("%PDF-1.4 test".utf8)
        let input = builder.buildStreamInput(
            chatId: "chat-1",
            prompt: "Please review this report",
            files: ["https://signed.example.com/report.pdf"],
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/report.pdf",
                    accessURL: "https://signed.example.com/report.pdf",
                    name: "report.pdf",
                    fileSize: "12 KB"
                )
            ],
            pdfDocuments: [ChatAIPDFDocument(filename: "report.pdf", data: pdfData)],
            medicalRecords: [],
            originalId: "turn-1",
            previousResponseID: nil,
            messagesData: []
        ) as? [[String: Any]]

        XCTAssertNotNil(input)
        let serialized = String(data: try! JSONSerialization.data(withJSONObject: input!), encoding: .utf8)
        XCTAssertTrue(serialized?.contains("\"type\":\"input_file\"") == true)
        XCTAssertTrue(serialized?.contains("report.pdf") == true)
        XCTAssertTrue(serialized?.contains("file_data") == true)
        XCTAssertTrue(serialized?.contains("base64,") == true)
        XCTAssertTrue(
            serialized?.contains("data:application/pdf;base64,") == true
                || serialized?.contains("data:application\\/pdf;base64,") == true
        )
        XCTAssertFalse(serialized?.contains("Attached files:\n- https://signed.example.com/report.pdf") == true)
    }

    func testFileAttachmentEnrichmentManager_DoesNotEmbedPDFBytes() {
        let manager = ChatAIFileAttachmentEnrichmentManager(
            inputBuilder: ChatAIConversationInputBuilder(maxHistoryMessages: 12)
        )
        let input = manager.buildFileEnrichmentInput(
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/report.pdf",
                    accessURL: "https://signed.example.com/report.pdf",
                    name: "report.pdf",
                    fileSize: "12 KB"
                )
            ]
        )

        let serialized = String(data: try! JSONSerialization.data(withJSONObject: input), encoding: .utf8)
        XCTAssertTrue(serialized?.contains("persistent_path:") == true)
        XCTAssertFalse(serialized?.contains("data:application/pdf;base64,") == true)
    }
}

private struct MockChatAIDocumentDataLoader: ChatAIDocumentDataLoading {
    let localDataByURL: [URL: Data]
    let remoteDataByURL: [URL: Data]

    func loadData(from url: URL) -> Data? {
        localDataByURL[url]
    }

    func loadData(fromRemoteURL url: URL) async throws -> Data {
        guard let data = remoteDataByURL[url] else {
            throw ChatAIDocumentLoadError.emptyPayload
        }
        return data
    }
}
