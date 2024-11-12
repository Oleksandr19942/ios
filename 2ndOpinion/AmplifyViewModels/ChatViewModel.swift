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
}
