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
        XCTAssertTrue(serialized?.contains("data:application/pdf;base64,") == true)
        XCTAssertFalse(serialized?.contains("Attached files:\n- https://signed.example.com/report.pdf") == true)
    }

    func testDocumentAttachmentResolver_DedupesLocalCopyWhenAttachedPDFAlreadyResolved() async {
        let localURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("report-\(UUID().uuidString).pdf")
        let localMarker = Data("LOCAL_PDF_MARKER".utf8)
        let remoteMarker = Data("REMOTE_PDF_MARKER".utf8)
        try? localMarker.write(to: localURL)

        defer {
            try? FileManager.default.removeItem(at: localURL)
        }

        let remoteURL = URL(string: "https://signed.example.com/report.pdf")!
        let loader = MockChatAIDocumentDataLoader(
            localDataByURL: [localURL: localMarker],
            remoteDataByURL: [remoteURL: remoteMarker]
        )
        let resolver = ChatAIDocumentAttachmentResolver(loader: loader)
        let documents = await resolver.resolvePDFDocuments(
            localDocumentURLs: [localURL],
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/report.pdf",
                    accessURL: remoteURL.absoluteString,
                    name: "report.pdf",
                    fileSize: nil
                )
            ]
        )

        XCTAssertEqual(documents.count, 1)
        XCTAssertEqual(documents.first?.data, remoteMarker)
    }

    func testDocumentAttachmentResolver_KeepsDistinctPDFsWithDifferentPersistentPaths() async {
        let remoteURLOne = URL(string: "https://signed.example.com/report-a.pdf")!
        let remoteURLTwo = URL(string: "https://signed.example.com/report-b.pdf")!
        let loader = MockChatAIDocumentDataLoader(
            localDataByURL: [:],
            remoteDataByURL: [
                remoteURLOne: Data("PDF_A".utf8),
                remoteURLTwo: Data("PDF_B".utf8)
            ]
        )
        let resolver = ChatAIDocumentAttachmentResolver(loader: loader)
        let documents = await resolver.resolvePDFDocuments(
            localDocumentURLs: [],
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/a/report.pdf",
                    accessURL: remoteURLOne.absoluteString,
                    name: "report.pdf",
                    fileSize: nil
                ),
                AIAttachedFileReference(
                    persistentPath: "https://files.example.com/b/report.pdf",
                    accessURL: remoteURLTwo.absoluteString,
                    name: "report.pdf",
                    fileSize: nil
                )
            ]
        )

        XCTAssertEqual(documents.count, 2)
        XCTAssertEqual(Set(documents.map(\.data)), Set([Data("PDF_A".utf8), Data("PDF_B".utf8)]))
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
