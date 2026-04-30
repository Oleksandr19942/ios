//
//  ChatDataMessageSortingTests.swift
//  2ndOpinionTests
//
//  Created by Oleksandr Metelev on 30.04.2026.
//

import XCTest
@testable import _ndOpinion

final class ChatDataMessageSortingTests: XCTestCase {

    // MARK: - Helpers

    private func make(
        id: String,
        isUser: Bool,
        createdAt: Date?,
        originalId: String? = nil,
        chatId: String = "chat"
    ) -> ChatDataMessage {
        ChatDataMessage(
            id: id,
            chatId: chatId,
            isUser: isUser,
            createdAt: createdAt,
            originalId: originalId
        )
    }

    private func date(_ value: TimeInterval) -> Date {
        Date(timeIntervalSince1970: value)
    }

    // MARK: - chronologicalComparator

    func testComparator_DistinctTimestamps_OrdersAscending() {
        let earlier = make(id: "a", isUser: true, createdAt: date(100))
        let later = make(id: "b", isUser: false, createdAt: date(200))

        XCTAssertTrue(ChatDataMessage.chronologicalComparator(earlier, later))
        XCTAssertFalse(ChatDataMessage.chronologicalComparator(later, earlier))
    }

    func testComparator_EqualTimestamps_UserBeforeAssistant() {
        let user = make(id: "user", isUser: true, createdAt: date(100))
        let assistant = make(id: "assistant", isUser: false, createdAt: date(100))

        XCTAssertTrue(ChatDataMessage.chronologicalComparator(user, assistant))
        XCTAssertFalse(ChatDataMessage.chronologicalComparator(assistant, user))
    }

    func testComparator_EqualTimestampsAndRoles_FallsBackToIdOrdering() {
        let lhs = make(id: "a", isUser: true, createdAt: date(100))
        let rhs = make(id: "b", isUser: true, createdAt: date(100))

        XCTAssertTrue(ChatDataMessage.chronologicalComparator(lhs, rhs))
        XCTAssertFalse(ChatDataMessage.chronologicalComparator(rhs, lhs))
    }

    func testComparator_NilCreatedAt_TreatedAsDistantPast() {
        let nilDate = make(id: "a", isUser: false, createdAt: nil)
        let realDate = make(id: "b", isUser: true, createdAt: date(100))

        XCTAssertTrue(ChatDataMessage.chronologicalComparator(nilDate, realDate))
    }

    // MARK: - chronologicallyOrdered: basic ordering

    func testOrdered_EmptyArray() {
        let result: [ChatDataMessage] = [].chronologicallyOrdered()
        XCTAssertTrue(result.isEmpty)
    }

    func testOrdered_SingleMessage() {
        let single = make(id: "a", isUser: true, createdAt: date(100))
        let result = [single].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["a"])
    }

    func testOrdered_AscendingByCreatedAt() {
        let m1 = make(id: "1", isUser: true, createdAt: date(300))
        let m2 = make(id: "2", isUser: false, createdAt: date(100))
        let m3 = make(id: "3", isUser: true, createdAt: date(200))

        let result = [m1, m2, m3].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["2", "3", "1"])
    }

    // MARK: - chronologicallyOrdered: user-first tiebreaker

    func testOrdered_EqualTimestamps_UserComesFirst() {
        let assistant = make(id: "a", isUser: false, createdAt: date(100))
        let user = make(id: "u", isUser: true, createdAt: date(100))

        let result = [assistant, user].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["u", "a"])
    }

    // MARK: - chronologicallyOrdered: originalId-pair fixup

    func testOrdered_AssistantBeforeUserWithSharedOriginalId_GetsReordered() {
        // Simulates the race where the backend stamped the assistant's
        // createdAt earlier than the user's, even though the user message
        // started the turn.
        let assistant = make(id: "a", isUser: false, createdAt: date(100), originalId: "turn-1")
        let user = make(id: "u", isUser: true, createdAt: date(150), originalId: "turn-1")

        let result = [assistant, user].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["u", "a"])
    }

    func testOrdered_OriginalIdGroup_PreservesOrderForUntouchedMessages() {
        let other = make(id: "x", isUser: true, createdAt: date(50))
        let assistant = make(id: "a", isUser: false, createdAt: date(100), originalId: "turn-1")
        let user = make(id: "u", isUser: true, createdAt: date(150), originalId: "turn-1")
        let trailing = make(id: "y", isUser: false, createdAt: date(200))

        let result = [trailing, user, assistant, other].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["x", "u", "a", "y"])
    }

    func testOrdered_MultipleAssistantsInSameOriginalIdGroup_StayAfterUser() {
        // E.g. a failed assistant attempt + a successful retry, both sharing
        // the same originalId as the user message.
        let assistant1 = make(id: "a1", isUser: false, createdAt: date(100), originalId: "turn-1")
        let assistant2 = make(id: "a2", isUser: false, createdAt: date(120), originalId: "turn-1")
        let user = make(id: "u", isUser: true, createdAt: date(150), originalId: "turn-1")

        let result = [assistant1, assistant2, user].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["u", "a1", "a2"])
    }

    func testOrdered_TwoIndependentOriginalIdGroups_FixedIndependently() {
        let a1 = make(id: "a1", isUser: false, createdAt: date(100), originalId: "turn-1")
        let u1 = make(id: "u1", isUser: true, createdAt: date(110), originalId: "turn-1")
        let a2 = make(id: "a2", isUser: false, createdAt: date(200), originalId: "turn-2")
        let u2 = make(id: "u2", isUser: true, createdAt: date(210), originalId: "turn-2")

        let result = [a1, u1, a2, u2].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["u1", "a1", "u2", "a2"])
    }

    func testOrdered_OriginalIdGroupAlreadyCorrect_NoChanges() {
        let user = make(id: "u", isUser: true, createdAt: date(100), originalId: "turn-1")
        let assistant = make(id: "a", isUser: false, createdAt: date(150), originalId: "turn-1")

        let result = [user, assistant].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["u", "a"])
    }

    func testOrdered_EmptyOriginalIdString_TreatedAsNoGroup() {
        let assistant = make(id: "a", isUser: false, createdAt: date(100), originalId: "  ")
        let user = make(id: "u", isUser: true, createdAt: date(150), originalId: "")

        // Without a meaningful originalId, the group fixup must NOT pull the
        // user message earlier in time.
        let result = [assistant, user].chronologicallyOrdered()
        XCTAssertEqual(result.map(\.id), ["a", "u"])
    }

    // MARK: - chronologicallyOrdered: determinism

    func testOrdered_IsDeterministicAcrossInputPermutations() {
        let messages = [
            make(id: "u1", isUser: true, createdAt: date(110), originalId: "turn-1"),
            make(id: "a1", isUser: false, createdAt: date(100), originalId: "turn-1"),
            make(id: "u2", isUser: true, createdAt: date(210), originalId: "turn-2"),
            make(id: "a2", isUser: false, createdAt: date(200), originalId: "turn-2"),
            make(id: "x", isUser: true, createdAt: date(50))
        ]
        let expected = ["x", "u1", "a1", "u2", "a2"]

        let permutationOne = [messages[0], messages[1], messages[2], messages[3], messages[4]]
        let permutationTwo = [messages[4], messages[3], messages[2], messages[1], messages[0]]
        let permutationThree = [messages[2], messages[0], messages[4], messages[1], messages[3]]

        XCTAssertEqual(permutationOne.chronologicallyOrdered().map(\.id), expected)
        XCTAssertEqual(permutationTwo.chronologicallyOrdered().map(\.id), expected)
        XCTAssertEqual(permutationThree.chronologicallyOrdered().map(\.id), expected)
    }
}
