//
//  ChatMessageNetworkService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import Foundation

protocol ChatMessageNetworkService {
    func fetchMessages(forChatId chatId: String, limit: Int, nextToken: String?) async throws -> (messages: [ChatMessage], nextToken: String?)
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]?, medicalRecords: [String]?, originalId: String?) async throws
    func fetchChats(forUserId userId: String) async throws -> [Chat]
}
