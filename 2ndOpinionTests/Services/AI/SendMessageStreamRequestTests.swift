import XCTest
@testable import _ndOpinion

final class SendMessageStreamRequestTests: XCTestCase {
    func testInit_NormalizesStorageKeysAndTrimsFields() throws {
        let storageKey = "public/users/user-1/chats/chat-1/files/photo.jpg"
        let presigned = "https://bucket.s3.amazonaws.com/\(storageKey)?X-Amz-Signature=abc"

        let request = try SendMessageStreamRequest(
            chatId: " chat-1 ",
            userId: " user-1 ",
            message: " Hello ",
            files: [presigned, storageKey],
            medicalRecords: ["record-1"],
            originalId: "turn-1"
        )

        XCTAssertEqual(request.chatId, "chat-1")
        XCTAssertEqual(request.userId, "user-1")
        XCTAssertEqual(request.message, "Hello")
        XCTAssertEqual(request.files, [storageKey])
        XCTAssertEqual(request.medicalRecords, ["record-1"])
        XCTAssertEqual(request.originalId, "turn-1")
    }

    func testInit_ThrowsWhenChatIdOrUserIdMissing() {
        XCTAssertThrowsError(
            try SendMessageStreamRequest(chatId: "", userId: "user-1", message: "Hi")
        ) { error in
            XCTAssertEqual(error as? AIStreamError, .server("chatId and userId are required."))
        }
    }

    func testEncodedBody_UsesJSONKeysExpectedByBackend() throws {
        let request = try SendMessageStreamRequest(
            chatId: "chat-1",
            userId: "user-1",
            message: "Review this",
            files: ["public/users/user-1/chats/chat-1/files/report.pdf"],
            medicalRecords: ["record-1"],
            originalId: "turn-1"
        )

        let data = try request.encodedBody()
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertEqual(json["chatId"] as? String, "chat-1")
        XCTAssertEqual(json["userId"] as? String, "user-1")
        XCTAssertEqual(json["message"] as? String, "Review this")
        XCTAssertEqual(json["files"] as? [String], ["public/users/user-1/chats/chat-1/files/report.pdf"])
        XCTAssertEqual(json["medicalRecords"] as? [String], ["record-1"])
        XCTAssertEqual(json["originalId"] as? String, "turn-1")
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
