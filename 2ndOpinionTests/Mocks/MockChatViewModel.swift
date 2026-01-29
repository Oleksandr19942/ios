//
//  MockChatViewModel.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
import SwiftData
@testable import _ndOpinion

@MainActor
final class MockChatViewModel: ObservableObject {
    @Published var chat: ChatData?
    @Published var chats: [ChatData] = []
    @Published var messagesData: [ChatDataMessage] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Call Tracking
    var fetchChatsCallCount = 0
    var fetchChatsArguments: [String] = []
    var restoreLastActiveChatCallCount = 0
    var fetchMessagesForChatCallCount = 0
    var fetchMessagesForChatArguments: [String] = []
    var addInitialMessagesIfFirstLaunchCallCount = 0
    var addInitialMessagesArguments: [String] = []
    var startListeningCallCount = 0
    var stopListeningCallCount = 0
    
    func fetchChats(_ userId: String) async {
        fetchChatsCallCount += 1
        fetchChatsArguments.append(userId)
    }
    
    func restoreLastActiveChat() async {
        restoreLastActiveChatCallCount += 1
    }
    
    func fetchMessagesForChat(chatId: String) async {
        fetchMessagesForChatCallCount += 1
        fetchMessagesForChatArguments.append(chatId)
    }
    
    func addInitialMessagesIfFirstLaunch(userName: String) {
        addInitialMessagesIfFirstLaunchCallCount += 1
        addInitialMessagesArguments.append(userName)
    }
    
    func startListening() {
        startListeningCallCount += 1
    }
    
    func stopListening() {
        stopListeningCallCount += 1
    }
    
    func reset() {
        chat = nil
        chats = []
        messagesData = []
        isLoading = false
        errorMessage = nil
        fetchChatsCallCount = 0
        fetchChatsArguments = []
        restoreLastActiveChatCallCount = 0
        fetchMessagesForChatCallCount = 0
        fetchMessagesForChatArguments = []
        addInitialMessagesIfFirstLaunchCallCount = 0
        addInitialMessagesArguments = []
        startListeningCallCount = 0
        stopListeningCallCount = 0
    }
}
