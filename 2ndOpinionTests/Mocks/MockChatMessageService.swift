//
//  MockChatMessageService.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
import Amplify
@testable import _ndOpinion

final class MockChatMessageService: ChatMessageService {
    
    // MARK: - Test Data
    var messages: [ChatDataMessage] = []
    var chats: [ChatData] = []
    var savedItems: [SavedItem] = []
    var nextTokenToReturn: String? = nil
    
    // MARK: - Error Simulation
    var shouldThrowError: Bool = false
    var errorToThrow: Error = NSError(domain: "MockChatMessageService", code: -1, userInfo: nil)
    
    // MARK: - Call Tracking
    var fetchMessagesCallCount = 0
    var fetchMessagesArguments: [(chatId: String, limit: Int, nextToken: String?)] = []
    var sendMessageCallCount = 0
    var sendMessageArguments: [(chatId: String, message: String?, userId: String, files: [String]?, medicalRecords: [String]?, originalId: String?)] = []
    var updateMessageCallCount = 0
    var updateMessageArguments: [(message: ChatMessage, action: MessageAction)] = []
    var fetchSavedMessagesCallCount = 0
    var fetchChatsCallCount = 0
    var fetchChatsArguments: [String] = []
    
    // MARK: - Callback
    var onNewMessages: (([ChatDataMessage]) -> Void)?
    
    // MARK: - ChatMessageService Protocol
    
    func fetchMessages(forChatId chatId: String, limit: Int, nextToken: String?) async throws -> (messages: [ChatDataMessage], nextToken: String?) {
        fetchMessagesCallCount += 1
        fetchMessagesArguments.append((chatId, limit, nextToken))
        if shouldThrowError {
            throw errorToThrow
        }
        return (messages.filter { $0.chatId == chatId }, nextTokenToReturn)
    }
    
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]?, medicalRecords: [String]?, originalId: String?) async throws {
        sendMessageCallCount += 1
        sendMessageArguments.append((chatId, message, userId, files, medicalRecords, originalId))
        if shouldThrowError {
            throw errorToThrow
        }
    }
    
    func updateMessage(message: ChatMessage, action: MessageAction) async throws -> ChatDataMessage {
        updateMessageCallCount += 1
        updateMessageArguments.append((message, action))
        if shouldThrowError {
            throw errorToThrow
        }
        return ChatDataMessage(chatMessage: message)
    }
    
    func fetchSavedMessages(userID: String) async -> [SavedItem] {
        fetchSavedMessagesCallCount += 1
        return savedItems
    }
    
    func fetchChats(forUserId userId: String) async -> [ChatData] {
        fetchChatsCallCount += 1
        fetchChatsArguments.append(userId)
        return chats
    }
    
    // MARK: - Test Helpers
    
    func reset() {
        messages = []
        chats = []
        savedItems = []
        nextTokenToReturn = nil
        shouldThrowError = false
        fetchMessagesCallCount = 0
        fetchMessagesArguments = []
        sendMessageCallCount = 0
        sendMessageArguments = []
        updateMessageCallCount = 0
        updateMessageArguments = []
        fetchSavedMessagesCallCount = 0
        fetchChatsCallCount = 0
        fetchChatsArguments = []
        onNewMessages = nil
    }
    
    func simulateNewMessages(_ newMessages: [ChatDataMessage]) {
        onNewMessages?(newMessages)
    }
}
