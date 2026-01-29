//
//  ChatDataMessageTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

final class ChatDataMessageTests: XCTestCase {
    
    // MARK: - Initialization Tests
    
    func testInit_DefaultValues() {
        // Given
        let chatId = "test-chat-id"
        
        // When
        let message = ChatDataMessage(chatId: chatId)
        
        // Then
        XCTAssertFalse(message.id.isEmpty)
        XCTAssertEqual(message.chatId, chatId)
        XCTAssertNil(message.userId)
        XCTAssertNil(message.content)
        XCTAssertNil(message.medicalRecords)
        XCTAssertFalse(message.isUser)
        XCTAssertNil(message.likeStatus)
        XCTAssertFalse(message.isBookmarked)
        XCTAssertNil(message.createdAt)
        XCTAssertNil(message.files)
        XCTAssertNil(message.links)
        XCTAssertNil(message.medication)
        XCTAssertNil(message.summary)
        XCTAssertNil(message.originalId)
        XCTAssertNil(message.owner)
        XCTAssertNil(message.actions)
        XCTAssertNil(message.updatedAt)
    }
    
    func testInit_WithAllParameters() {
        // Given
        let id = "test-id"
        let chatId = "chat-id"
        let userId = "user-id"
        let content = "Hello, world!"
        let medicalRecords = ["record1", "record2"]
        let isUser = true
        let likeStatus = 1
        let isBookmarked = true
        let createdAt = Date()
        let links = ["link1", "link2"]
        let medication = ["med1"]
        let originalId = "original-id"
        let owner = "owner-id"
        
        // When
        let message = ChatDataMessage(
            id: id,
            chatId: chatId,
            userId: userId,
            content: content,
            medicalRecords: medicalRecords,
            isUser: isUser,
            likeStatus: likeStatus,
            isBookmarked: isBookmarked,
            createdAt: createdAt,
            links: links,
            medication: medication,
            originalId: originalId,
            owner: owner
        )
        
        // Then
        XCTAssertEqual(message.id, id)
        XCTAssertEqual(message.chatId, chatId)
        XCTAssertEqual(message.userId, userId)
        XCTAssertEqual(message.content, content)
        XCTAssertEqual(message.medicalRecords, medicalRecords)
        XCTAssertEqual(message.isUser, isUser)
        XCTAssertEqual(message.likeStatus, likeStatus)
        XCTAssertEqual(message.isBookmarked, isBookmarked)
        XCTAssertEqual(message.createdAt, createdAt)
        XCTAssertEqual(message.links, links)
        XCTAssertEqual(message.medication, medication)
        XCTAssertEqual(message.originalId, originalId)
        XCTAssertEqual(message.owner, owner)
    }
    
    // MARK: - ChatMessage Conversion Tests
    
    func testInitFromChatMessage() {
        // Given
        let chatMessage = ChatMessage(
            id: "test-id",
            chatId: "chat-id",
            userId: "user-id",
            content: "Test content",
            isUser: true,
            likeStatus: 1,
            isBookmarked: true,
            createdAt: Temporal.DateTime.now()
        )
        
        // When
        let dataMessage = ChatDataMessage(chatMessage: chatMessage)
        
        // Then
        XCTAssertEqual(dataMessage.id, chatMessage.id)
        XCTAssertEqual(dataMessage.chatId, chatMessage.chatId)
        XCTAssertEqual(dataMessage.userId, chatMessage.userId)
        XCTAssertEqual(dataMessage.content, chatMessage.content)
        XCTAssertEqual(dataMessage.isUser, chatMessage.isUser ?? false)
        XCTAssertEqual(dataMessage.likeStatus, chatMessage.likeStatus)
        XCTAssertEqual(dataMessage.isBookmarked, chatMessage.isBookmarked ?? false)
    }
    
    func testToChatMessage() {
        // Given
        let dataMessage = ChatDataMessage(
            id: "test-id",
            chatId: "chat-id",
            userId: "user-id",
            content: "Test content",
            isUser: true,
            likeStatus: 1,
            isBookmarked: true,
            createdAt: Date()
        )
        
        // When
        let chatMessage = dataMessage.toChatMessage()
        
        // Then
        XCTAssertEqual(chatMessage.id, dataMessage.id)
        XCTAssertEqual(chatMessage.chatId, dataMessage.chatId)
        XCTAssertEqual(chatMessage.userId, dataMessage.userId)
        XCTAssertEqual(chatMessage.content, dataMessage.content)
        XCTAssertEqual(chatMessage.isUser, dataMessage.isUser)
        XCTAssertEqual(chatMessage.likeStatus, dataMessage.likeStatus)
        XCTAssertEqual(chatMessage.isBookmarked, dataMessage.isBookmarked)
    }
    
    func testRoundTripConversion() {
        // Given
        let original = ChatMessage(
            id: "roundtrip-id",
            chatId: "chat-id",
            content: "Round trip test",
            isUser: true,
            likeStatus: -1,
            isBookmarked: false
        )
        
        // When
        let dataMessage = ChatDataMessage(chatMessage: original)
        let converted = dataMessage.toChatMessage()
        
        // Then
        XCTAssertEqual(converted.id, original.id)
        XCTAssertEqual(converted.chatId, original.chatId)
        XCTAssertEqual(converted.content, original.content)
        XCTAssertEqual(converted.isUser, original.isUser)
        XCTAssertEqual(converted.likeStatus, original.likeStatus)
        XCTAssertEqual(converted.isBookmarked, original.isBookmarked)
    }
    
    // MARK: - Nil Handling Tests
    
    func testInitFromChatMessage_NilValues() {
        // Given
        let chatMessage = ChatMessage(
            chatId: "chat-id",
            isUser: nil,
            isBookmarked: nil
        )
        
        // When
        let dataMessage = ChatDataMessage(chatMessage: chatMessage)
        
        // Then
        XCTAssertFalse(dataMessage.isUser)
        XCTAssertFalse(dataMessage.isBookmarked)
    }
    
    // MARK: - Identifiable Tests
    
    func testIdentifiable() {
        // Given
        let id1 = "unique-id-1"
        let id2 = "unique-id-2"
        
        // When
        let message1 = ChatDataMessage(id: id1, chatId: "chat")
        let message2 = ChatDataMessage(id: id2, chatId: "chat")
        
        // Then
        XCTAssertNotEqual(message1.id, message2.id)
    }
}
