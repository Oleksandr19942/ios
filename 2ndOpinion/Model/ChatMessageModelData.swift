//
//  Message.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 14.06.2024.
//

import Foundation
import SwiftData

//struct ChatMessage: Hashable {
//    let text: String
//    let isUser: Bool
//}

enum LikeStatus: String, Codable {
    case like = "ic_liked"
    case dislike = "ic_disliked"
}

@Model
class ChatMessageModelData: Identifiable {
    var id: UUID = UUID()
    @Relationship(inverse: \ChatModelData.messages)
    var chatId: UUID?
    var content: String?
    var text: String
    var isUser: Bool
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var likeStatus: LikeStatus?
    var isBookmarked: Bool = false
    
    //TODO: add proper data fields
    init(chatId: UUID?, text: String, isUser: Bool) {
        self.chatId = chatId
        self.text = text
        self.isUser = isUser
    }
    
    init(chatId: UUID?, text: String, isUser: Bool, isBookmarked: Bool) {
        self.chatId = chatId
        self.text = text
        self.isUser = isUser
        self.isBookmarked = isBookmarked
    }
}
