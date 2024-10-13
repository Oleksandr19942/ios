//
//  Chat.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 14.06.2024.
//

import Foundation
import SwiftData

@Model
class ChatModelData: Identifiable {
    var id: UUID = UUID()
    var topic: String
    @Relationship(inverse: \UserModelData.chats)
    var userId: UUID?
    @Relationship(deleteRule: .cascade)
    var messages: [ChatMessageModelData]?
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    
    //TODO: add proper data fields
    init(userId: UUID?, topic: String) {
        self.userId = userId
        self.topic = topic
    }
    
    func addMessage(message: ChatMessageModelData) -> Void {
        var message = ChatMessageModelData(chatId: self.id, text: message.text, isUser: message.isUser)
        self.messages?.append(message)
    }
}
