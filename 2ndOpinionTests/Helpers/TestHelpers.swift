//
//  TestHelpers.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
import SwiftData
import XCTest
import Amplify
@testable import _ndOpinion

// MARK: - Test Data Factory

enum TestDataFactory {
    
    // MARK: - UserDataModel
    
    static func createUserDataModel(
        id: String = UUID().uuidString,
        displayName: String? = "John Doe",
        firstName: String? = "John",
        middleName: String? = nil,
        lastName: String? = "Doe",
        email: String? = "john@example.com",
        gender: String? = "Male",
        birthday: String? = "1990-01-01",
        accountType: UserAccountType? = .main
    ) -> UserDataModel {
        return UserDataModel(
            id: id,
            displayName: displayName,
            firstName: firstName,
            middleName: middleName,
            lastName: lastName,
            email: email,
            gender: gender,
            birthday: birthday,
            accountType: accountType
        )
    }
    
    static func createIncompleteUserDataModel(
        id: String = UUID().uuidString
    ) -> UserDataModel {
        return UserDataModel(
            id: id,
            displayName: nil,
            firstName: nil,
            lastName: nil,
            gender: nil,
            birthday: nil
        )
    }
    
    // MARK: - User (Amplify Model)
    
    static func createUser(
        id: String = UUID().uuidString,
        displayName: String? = "John Doe",
        firstName: String? = "John",
        lastName: String? = "Doe",
        accountType: UserAccountType? = .main
    ) -> User {
        return User(
            id: id,
            displayName: displayName,
            firstName: firstName,
            lastName: lastName,
            accountType: accountType
        )
    }
    
    static func createChildUser(
        id: String = UUID().uuidString,
        displayName: String? = "Child User"
    ) -> User {
        return User(
            id: id,
            displayName: displayName,
            accountType: .child
        )
    }
    
    // MARK: - ChatData
    
    static func createChatData(
        id: String = UUID().uuidString,
        userId: String = UUID().uuidString,
        topic: String? = "Test Chat"
    ) -> ChatData {
        return ChatData(
            id: id,
            topic: topic,
            userId: userId
        )
    }
    
    // MARK: - ChatDataMessage
    
    static func createChatDataMessage(
        id: String = UUID().uuidString,
        chatId: String = UUID().uuidString,
        content: String = "Test message",
        isUser: Bool = true,
        isBookmarked: Bool = false,
        likeStatus: Int? = nil
    ) -> ChatDataMessage {
        return ChatDataMessage(
            id: id,
            chatId: chatId,
            content: content,
            isUser: isUser,
            likeStatus: likeStatus,
            isBookmarked: isBookmarked,
            createdAt: Date()
        )
    }
    
    // MARK: - ChatMessage (Amplify Model)
    
    static func createChatMessage(
        id: String = UUID().uuidString,
        chatId: String = UUID().uuidString,
        content: String = "Test message",
        isUser: Bool = true,
        isBookmarked: Bool? = false,
        likeStatus: Int? = nil
    ) -> ChatMessage {
        return ChatMessage(
            id: id,
            chatId: chatId,
            content: content,
            isUser: isUser,
            likeStatus: likeStatus,
            isBookmarked: isBookmarked,
            createdAt: Temporal.DateTime.now()
        )
    }
}

// MARK: - Async Test Helpers

extension XCTestCase {
    
    func waitForCondition(
        timeout: TimeInterval = 5.0,
        condition: @escaping () -> Bool
    ) async throws {
        let start = Date()
        while !condition() {
            if Date().timeIntervalSince(start) > timeout {
                throw TestError.timeout
            }
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        }
    }
}

enum TestError: Error {
    case timeout
    case mockError
    case unexpectedResult
}

// MARK: - In-Memory Model Container

@MainActor
func createInMemoryModelContainer() -> ModelContainer {
    let schema = Schema([
        FileDataModel.self,
        UserDataModel.self,
        ChatDataMessage.self,
        ChatData.self,
        SummaryDataModel.self
    ])
    let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    do {
        return try ModelContainer(for: schema, configurations: [configuration])
    } catch {
        fatalError("Failed to create in-memory ModelContainer for tests: \(error)")
    }
}
