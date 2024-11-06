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
    @Published var chats: [Chat] = []
    @Published var messages: [ChatMessage] = []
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
                self.chats.append(contentsOf: chats)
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
    
    func sendMessage(message: String) async {
        isLoading = true
        errorMessage = nil
        
//        let newMessage = Chat
//        
//        do {
//            let result = try await Amplify.API.mutate(request: .create(newMessage))
//            switch result {
//            case .success(let savedMessage):
//                print("Message sent successfully: \(savedMessage)")
//                self.messages.append(savedMessage)
//            case .failure(let apiError):
//                print("Failed to send message: \(apiError)")
//                self.errorMessage = "Failed to send message: \(apiError)"
//            }
//        } catch let apiError as APIError {
//            print("API error while sending message: \(apiError)")
//            self.errorMessage = "Unable to send message: \(apiError.errorDescription)"
//        } catch {
//            print("Unexpected error: \(error)")
//            self.errorMessage = "An unexpected error occurred. Please try again."
//        }
        
        isLoading = false
    }
    
    
    func sendMessageCustomQuery(message: String, chatId: String) async {
        isLoading = true
        errorMessage = nil
        
        let customQuery = """
            query SendMessage {
              sendMessage {
                chatId
                message
                type
              }
            }
            """
        
        let request = GraphQLRequest<ChatMessage>(
            document: customQuery,
            variables: ["message" : message, "type": "text", "chatId": chatId],
            responseType: ChatMessage.self
        )
        
        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let savedMessage):
                print("Message sent successfully: \(savedMessage)")
                self.messages.append(savedMessage)
            case .failure(let apiError):
                print("Failed to send message: \(apiError)")
                self.errorMessage = "Failed to send message: \(apiError)"
            }
        } catch let apiError as APIError {
            print("API error while sending message: \(apiError)")
            self.errorMessage = "Unable to send message: \(apiError.errorDescription)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
        
        isLoading = false
    }
}
