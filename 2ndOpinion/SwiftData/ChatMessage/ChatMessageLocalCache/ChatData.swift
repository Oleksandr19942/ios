//
//  ChatData.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 10.10.2025.
//


import Foundation
import SwiftData

@Model
final class ChatData: Identifiable, @unchecked Sendable {
    @Attribute(.unique) var id: String
    var topic: String?
    var userId: String
    var createdAt: Date?
    var owner: String?
    var updatedAt: Date?
    
    init(
        id: String = UUID().uuidString,
        topic: String? = nil,
        userId: String,
        createdAt: Date? = nil,
        owner: String? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.topic = topic
        self.userId = userId
        self.createdAt = createdAt
        self.owner = owner
        self.updatedAt = updatedAt
    }
}

extension ChatData {
    convenience init(from chat: Chat) {
        self.init(
            id: chat.id,
            topic: chat.topic,
            userId: chat.userId,
            createdAt: chat.createdAt?.foundationDate,
            owner: chat.owner,
            updatedAt: chat.updatedAt?.foundationDate
        )
    }
}

