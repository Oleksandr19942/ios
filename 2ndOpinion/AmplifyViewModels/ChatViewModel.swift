//
//  ChatViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 03.11.2024.
//

import Amplify
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var chat: Chat?
    @Published var allChats: [Chat] = []
    @Published var messages: [ChatMessage] = []
    @Published var bookmarkedMessages: [ChatMessage] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var sortedMessages: [ChatMessage] {
        messages.sorted { (message1, message2) -> Bool in
            guard let createdAt1 = message1.createdAt, let createdAt2 = message2.createdAt else {
                return false
            }
            return createdAt1 < createdAt2
        }
    }
    
    var bookmarkedMessagesSaved: [ChatMessage] {
        messages
            .filter { $0.isBookmarked == true }
            .sorted { (message1, message2) -> Bool in
                guard let createdAt1 = message1.createdAt, let createdAt2 = message2.createdAt else {
                    return false
                }
                return createdAt1 < createdAt2
            }
    }
    
    func fetchAllChats() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .list(Chat.self))
            switch result {
            case .success(let chats):
                print("Chats fetched successfully: \(chats)")
                self.allChats.append(contentsOf: chats)
            case .failure(let error):
                print("Failed to fetch chat: \(error)")
                self.errorMessage = "Failed to fetch chat: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch chat: \(error)")
            self.errorMessage = "Failed to fetch chat: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func getChatByUserID(_ userID: String) async {
        let request = GraphQLRequest<Chat>.list(Chat.self, where: Chat.keys.userId == userID)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let chatData):
                if !chatData.isEmpty {
                    print("Chat data fetched successfully for userID: \(userID)")
                    self.chat = chatData.first
                } else {
                    print("No Chat data found for userID: \(userID)")
                    self.errorMessage = "No Chat data found."
                }
            case .failure(let error):
                print("Failed to fetch Chat data: \(error)")
                self.errorMessage = "Failed to fetch Chat data: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to fetch Chat data: \(error)")
            self.errorMessage = "Failed to fetch Chat data: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateChat(chat: Chat) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .update(chat))
            switch result {
            case .success(let updatedChat):
                print("Chat updated successfully: \(updatedChat)")
            case .failure(let error):
                print("Failed to update chat: \(error)")
                self.errorMessage = "Failed to update chat: \(error)"
            }
        } catch let error as APIError {
            print("Failed to update chat: \(error)")
            self.errorMessage = "Failed to update chat: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func updateBookmark(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].isBookmarked = !(messages[index].isBookmarked ?? false)
            print("Bookmark status changed for message ID: \(message.id), new status: \(messages[index].isBookmarked ?? false)")

            Task {
                await updateMessageInDatabase(messages[index])
            }
        }
    }


    func updateLike(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].likeStatus = messages[index].likeStatus == 1 ? nil : 1
            print("Like status changed for message ID: \(message.id), new status: \(messages[index].likeStatus ?? -1)")

            Task {
                await updateMessageInDatabase(messages[index])
            }
        }
    }

    func updateDislike(for message: ChatMessage) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index].likeStatus = messages[index].likeStatus == -1 ? nil : -1
            print("Dislike status changed for message ID: \(message.id), new status: \(messages[index].likeStatus ?? -1)")

            Task {
                await updateMessageInDatabase(messages[index])
            }
        }
    }

    func updateMessageInDatabase(_ message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        
        let updatedMessage = message
        
        let _: [String: Any] = [
            "likeStatus": updatedMessage.likeStatus ?? NSNull()
        ]
        
        do {
            let result = try await Amplify.API.mutate(request: .update(updatedMessage))
            switch result {
            case .success(let updatedChatMessage):
                print("Message updated successfully in the database: \(updatedChatMessage)")
            case .failure(let error):
                print("Failed to update message: \(error)")
                self.errorMessage = "Failed to update message: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("Failed to update message: \(error)")
            self.errorMessage = "Failed to update message: \(error.localizedDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
}
