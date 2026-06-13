import XCTest
@testable import _ndOpinion

final class ChatStreamingCoordinatorTests: XCTestCase {
    func testMakeRequest_MergesAttachedFilesAndNormalizesStorageKeys() throws {
        let storageKey = "public/users/user-1/chats/chat-1/files/report.pdf"
        let coordinator = ChatStreamingCoordinator()

        let request = try coordinator.makeRequest(
            chatId: "chat-1",
            userId: "user-1",
            message: "Review",
            files: nil,
            attachedFiles: [
                AIAttachedFileReference(
                    persistentPath: storageKey,
                    accessURL: "https://signed.example.com/report.pdf",
                    name: "report.pdf",
                    fileSize: "12 KB"
                )
            ],
            medicalRecords: nil,
            originalId: "turn-1"
        )

        XCTAssertEqual(request.files, [storageKey])
        XCTAssertEqual(request.originalId, "turn-1")
    }

    func testMakeRequest_ThrowsForEmptyPayload() {
        let coordinator = ChatStreamingCoordinator()

        XCTAssertThrowsError(
            try coordinator.makeRequest(
                chatId: "chat-1",
                userId: "user-1",
                message: "",
                files: nil,
                attachedFiles: [],
                medicalRecords: nil,
                originalId: nil
            )
        ) { error in
            XCTAssertEqual(error as? AIStreamError, .server("Message is empty."))
        }
    }

    func testExecuteStream_UsesInjectedClientAndURLProvider() async throws {
        let mockClient = MockBackendStreamClient()
        mockClient.streamResult = BackendStreamResult(fullText: "Done", encounteredToolActivity: false)

        let streamURL = URL(string: "https://example.com/stream")!
        let coordinator = ChatStreamingCoordinator(
            streamClient: mockClient,
            streamURLProvider: { streamURL }
        )

        let request = try SendMessageStreamRequest(
            chatId: "chat-1",
            userId: "user-1",
            message: "Hello"
        )

        let result = try await coordinator.executeStream(
            request: request,
            accessToken: "token",
            onTextUpdate: { _ in },
            onToolActivity: nil
        )

        XCTAssertEqual(result.fullText, "Done")
        XCTAssertEqual(mockClient.lastRequest, request)
        XCTAssertEqual(mockClient.lastAccessToken, "token")
    }

    func testExecuteStream_ThrowsWhenURLMissing() async throws {
        let coordinator = ChatStreamingCoordinator(streamURLProvider: { nil })
        let request = try SendMessageStreamRequest(
            chatId: "chat-1",
            userId: "user-1",
            message: "Hello"
        )

        do {
            _ = try await coordinator.executeStream(
                request: request,
                accessToken: "token",
                onTextUpdate: { _ in }
            )
            XCTFail("Expected missing URL error.")
        } catch let error as AIStreamError {
            XCTAssertEqual(error, .server("AI stream URL is not configured."))
        }
    }
}

private extension AIStreamError {
    static func == (lhs: AIStreamError, rhs: AIStreamError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidResponse, .invalidResponse):
            return true
        case (.server(let left), .server(let right)):
            return left == right
        case (.rateLimited(let leftMessage, let leftRetry), .rateLimited(let rightMessage, let rightRetry)):
            return leftMessage == rightMessage && leftRetry == rightRetry
        default:
            return false
        }
    }
}
