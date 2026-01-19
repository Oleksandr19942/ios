//
//  ChatMessageService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Foundation

protocol ChatMessageService {
    func fetchMessages(forChatId chatId: String, limit: Int, nextToken: String?) async throws -> (messages: [ChatDataMessage], nextToken: String?)
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]?, medicalRecords: [String]?, originalId: String?) async throws
    func updateMessage(message: ChatMessage, action: MessageAction) async throws -> ChatDataMessage
    func fetchSavedMessages(userID: String) async -> [SavedItem]
    func fetchChats(forUserId userId: String) async -> [ChatData]
    var onNewMessages: (([ChatDataMessage]) -> Void)? { get set }
}
