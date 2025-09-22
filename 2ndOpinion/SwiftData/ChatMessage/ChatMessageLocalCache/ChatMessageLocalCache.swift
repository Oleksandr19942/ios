//
//  ChatMessageLocalCache.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.09.2025.
//

import SwiftData
import Foundation

actor ChatMessageLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchMessages(forChatId chatId: String) async throws -> [ChatDataMessage] {
        let descriptor = FetchDescriptor<ChatDataMessage>(
            predicate: #Predicate { $0.chatId == chatId },
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        let messages = try modelContext.fetch(descriptor)
        print("🗂️ Отримано \(messages.count) повідомлень з локального кешу для chatId: \(chatId)")
        return messages
    }
    
    func saveMessages(_ messages: [ChatDataMessage]) async throws {
        for message in messages {
            let idToFind = message.id
            let fetchDescriptor = FetchDescriptor<ChatDataMessage>(
                predicate: #Predicate { $0.id == idToFind }
            )
            let existingMessages = try modelContext.fetch(fetchDescriptor)

            if let existing = existingMessages.first {
                existing.content = message.content
                existing.isBookmarked = message.isBookmarked
                existing.likeStatus = message.likeStatus
                existing.updatedAt = message.updatedAt
                existing.files = message.files
                existing.links = message.links
                existing.medicalRecords = message.medicalRecords
                existing.summary = message.summary
            } else {
                modelContext.insert(message)
            }
        }
        try modelContext.save()
    }
}
