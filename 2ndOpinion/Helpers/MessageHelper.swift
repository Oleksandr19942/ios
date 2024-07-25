//
//  MessageHelper.swift
//  2ndOpinion
//
//  Created by Nikanr on 25.07.2024.
//

import SwiftUI
import SwiftData

struct MessageHelper {
    private let user: User
    private let modelContext: ModelContext
    
    init(user: User, modelContext: ModelContext) {
        self.user = user
        self.modelContext = modelContext
    }
    
    func saveMessage(_ text: String, isUser: Bool) {
        let message = ChatMessage(chatId: user.chats?.first?.id, text: text, isUser: isUser)
        
        modelContext.insert(message)
        do {
            try modelContext.save()
        } catch {
            fatalError("Faild to save message: \(error)")
        }
    }
}
