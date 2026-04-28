//
//  ChatMessageLocalCache.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.09.2025.
//

import SwiftData
import Foundation

@MainActor
final class ChatMessageLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchChats(forUserId userId: String) throws -> [ChatData] {
        let descriptor = FetchDescriptor<ChatData>(
            predicate: #Predicate { chat in
                chat.userId == userId &&
                (chat.topic == nil || chat.topic != "Saved Messages")
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )

        return try modelContext.fetch(descriptor)
    }
    
    func saveChat(_ chat: ChatData) async throws {
        let chatId = chat.id

        let fetchDescriptor = FetchDescriptor<ChatData>(
            predicate: #Predicate { (existing: ChatData) -> Bool in
                existing.id == chatId
            }
        )
        if let existing = try modelContext.fetch(fetchDescriptor).first {
            existing.topic = chat.topic
            existing.userId = chat.userId
            existing.createdAt = chat.createdAt
            existing.owner = chat.owner
            existing.updatedAt = chat.updatedAt
        } else {
            modelContext.insert(chat)
        }

        try modelContext.save()
    }
    
    func deleteChat(withId chatId: String) async throws {
        let fetchDescriptor = FetchDescriptor<ChatData>(
            predicate: #Predicate { (existing: ChatData) -> Bool in
                existing.id == chatId
            }
        )
        if let chat = try modelContext.fetch(fetchDescriptor).first {
            modelContext.delete(chat)
            try modelContext.save()
        }
    }

    func fetchMessages(forChatId chatId: String) async throws -> [ChatDataMessage] {
        let descriptor = FetchDescriptor<ChatDataMessage>(
            predicate: #Predicate { $0.chatId == chatId },
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let messages = try modelContext.fetch(descriptor)
        return messages
    }

    func fetchBookmarkedMessages(forUserId userId: String) async throws -> [ChatDataMessage] {
        let descriptor = FetchDescriptor<ChatDataMessage>(
            predicate: #Predicate { message in
                message.isBookmarked == true && message.userId == userId
            },
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let messages = try modelContext.fetch(descriptor)
        return messages
    }
    
    func saveMessages(_ messages: [ChatDataMessage]) async throws {
        var latestMessageById: [String: ChatDataMessage] = [:]
        for message in messages {
            latestMessageById[message.id] = message
        }
        guard !latestMessageById.isEmpty else { return }
        let incomingIds = Set(latestMessageById.keys)
        let allMessages = try modelContext.fetch(FetchDescriptor<ChatDataMessage>())
        var existingById: [String: ChatDataMessage] = [:]
        var duplicateExistingMessages: [ChatDataMessage] = []
        for cachedMessage in allMessages where incomingIds.contains(cachedMessage.id) {
            if existingById[cachedMessage.id] == nil {
                existingById[cachedMessage.id] = cachedMessage
            } else {
                duplicateExistingMessages.append(cachedMessage)
            }
        }

        for (id, message) in latestMessageById {
            if let existing = existingById[id] {
                existing.content = message.content
                existing.isBookmarked = message.isBookmarked
                existing.likeStatus = message.likeStatus
                existing.updatedAt = message.updatedAt
                existing.files = message.files
                existing.links = message.links
                existing.medicalRecords = message.medicalRecords
                existing.summary = message.summary
                existing.actions = message.actions
            } else {
                modelContext.insert(message)
            }
        }
        
        for duplicate in duplicateExistingMessages {
            modelContext.delete(duplicate)
        }

        try modelContext.save()
    }
    
    func clearSummary(withId summaryId: String) async throws {
        let fetchDescriptor = FetchDescriptor<ChatDataMessage>()
        let allMessages = try modelContext.fetch(fetchDescriptor)

        let messagesWithSummary = allMessages.filter { $0.summary?.id == summaryId }

        guard !messagesWithSummary.isEmpty else { return }

        for message in messagesWithSummary {
            modelContext.delete(message)
        }
        try modelContext.save()
    }
}
