import XCTest
@testable import _ndOpinion

final class ChatMessageDeduplicatorTests: XCTestCase {
    func testDeduplicateUserMessages_ByOriginalId() {
        let local = makeUserMessage(
            id: "local-user",
            originalId: "turn-1",
            content: "Review this photo",
            createdAt: Date(timeIntervalSince1970: 10)
        )
        let server = makeUserMessage(
            id: "server-user",
            originalId: "turn-1",
            content: "Review this photo",
            createdAt: Date(timeIntervalSince1970: 11)
        )

        let result = ChatMessageDeduplicator.deduplicate([local, server])

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "server-user")
    }

    func testDeduplicateAssistantMessages_ByOriginalId() {
        let placeholder = makeAssistantMessage(
            id: "placeholder",
            originalId: "turn-1",
            content: "Here is the answer",
            createdAt: Date(timeIntervalSince1970: 10)
        )
        let server = makeAssistantMessage(
            id: "server-assistant",
            originalId: "turn-1",
            content: "Here is the answer",
            createdAt: Date(timeIntervalSince1970: 11)
        )

        let result = ChatMessageDeduplicator.deduplicate(
            [placeholder, server],
            context: ChatMessageDeduplicator.Context(placeholderMessageIDs: ["placeholder"])
        )

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "server-assistant")
    }

    func testDeduplicateAssistantMessages_ByMatchingContentWithinWindow() {
        let streamingCopy = makeAssistantMessage(
            id: "stream-copy",
            content: "Duplicate reply",
            createdAt: Date(timeIntervalSince1970: 20)
        )
        let subscriptionCopy = makeAssistantMessage(
            id: "subscription-copy",
            content: "Duplicate reply",
            createdAt: Date(timeIntervalSince1970: 21)
        )

        let result = ChatMessageDeduplicator.deduplicate([streamingCopy, subscriptionCopy])

        XCTAssertEqual(result.count, 1)
    }

    func testDeduplicateUserMessages_ByMedicalRecordsAndContent() {
        let local = makeUserMessage(
            id: "local-user",
            content: "",
            medicalRecords: ["record-1"],
            createdAt: Date(timeIntervalSince1970: 10)
        )
        let server = makeUserMessage(
            id: "server-user",
            content: "",
            medicalRecords: ["record-1"],
            createdAt: Date(timeIntervalSince1970: 11)
        )

        let result = ChatMessageDeduplicator.deduplicate([local, server])

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "server-user")
    }

    func testDeduplicateUserMessages_ByMatchingFilesAndContent() {
        let storageKey = "public/users/user-1/chats/chat-1/files/photo.jpg"
        let local = makeUserMessage(
            id: "local-user",
            content: "What is in this image?",
            files: [CustomDataFilesType(link: storageKey, name: "photo.jpg")],
            createdAt: Date(timeIntervalSince1970: 10)
        )
        let server = makeUserMessage(
            id: "server-user",
            content: "What is in this image?",
            files: [CustomDataFilesType(link: "https://bucket.s3.amazonaws.com/\(storageKey)?X-Amz-Signature=abc", name: "photo.jpg")],
            createdAt: Date(timeIntervalSince1970: 11)
        )

        let result = ChatMessageDeduplicator.deduplicate([local, server])

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "server-user")
    }

    func testDeduplicateAssistantMessages_PreservesSummaryWhenMergingServerReply() {
        let localWithSummary = makeAssistantMessage(
            id: "local-assistant",
            originalId: "turn-1",
            content: "",
            createdAt: Date(timeIntervalSince1970: 10)
        )
        localWithSummary.summary = CustomDataSummaryInChatType(
            id: "summary-1",
            title: "SOAP",
            status: SummeryInChatStatus.pending.rawValue
        )

        let serverReply = makeAssistantMessage(
            id: "server-assistant",
            originalId: "turn-1",
            content: "I am generating your summary.",
            createdAt: Date(timeIntervalSince1970: 11)
        )

        let result = ChatMessageDeduplicator.deduplicate([localWithSummary, serverReply])

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "server-assistant")
        XCTAssertEqual(result.first?.summary?.id, "summary-1")
        XCTAssertEqual(result.first?.content, "I am generating your summary.")
    }

    private func makeUserMessage(
        id: String,
        originalId: String? = nil,
        content: String,
        medicalRecords: [String]? = nil,
        files: [CustomDataFilesType]? = nil,
        createdAt: Date
    ) -> ChatDataMessage {
        ChatDataMessage(
            id: id,
            chatId: "chat-1",
            content: content,
            medicalRecords: medicalRecords,
            isUser: true,
            createdAt: createdAt,
            files: files,
            originalId: originalId
        )
    }

    private func makeAssistantMessage(
        id: String,
        originalId: String? = nil,
        content: String,
        createdAt: Date
    ) -> ChatDataMessage {
        ChatDataMessage(
            id: id,
            chatId: "chat-1",
            content: content,
            isUser: false,
            createdAt: createdAt,
            originalId: originalId
        )
    }
}
