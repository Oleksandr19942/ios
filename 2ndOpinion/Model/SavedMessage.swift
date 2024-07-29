//
//  SavedMessage.swift
//  2ndOpinion
//
//  Created by Nikandr on 19.07.2024.
//

import Foundation
import SwiftData

@Model
class SavedMessage: Identifiable {
    var id: UUID = UUID()
    @Relationship(inverse: \Chat.savedMessages)
    var content: String?
    var text: String
    var isUser: Bool
    var createdAt: Int = Int(Date().timeIntervalSince1970)
    var likeStatus: LikeStatus?
    
    init(text: String, isUser: Bool) {
        self.text = text
        self.isUser = isUser
    }
}
