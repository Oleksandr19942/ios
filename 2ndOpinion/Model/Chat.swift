//
//  Chat.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 14.06.2024.
//

import Foundation
import SwiftData

@Model
class Chat: Identifiable {
    var id: UUID = UUID()
    var topic: String
    @Relationship(inverse: \User.chats)
    var userId: UUID?
    @Relationship(deleteRule: .cascade)
    var messages: [ChatMessage]?
    var savedMessages: [SavedMessage]?
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    
    //TODO: add proper data fields
    init(userId: UUID?, topic: String) {
        self.userId = userId
        self.topic = topic
    }
    
    func addMessage(message: ChatMessage) -> Void {
        var message = ChatMessage(chatId: self.id, text: message.text, isUser: message.isUser)
        self.messages?.append(message)
    }
    
    func saveMessage(message: SavedMessage) -> Void {
        var message = SavedMessage(text: message.text, isUser: message.isUser)
        self.savedMessages?.append(message)
    }
}
