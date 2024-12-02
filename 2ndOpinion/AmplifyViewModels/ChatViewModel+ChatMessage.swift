//
//  ChatViewModel+ChatMessage.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.11.2024.
//

import Foundation
import Amplify

@MainActor
extension ChatViewModel {
    
    func sendMessage(chatId: String, message: String) async {
        isLoadingMessages = true
        errorMessage = nil
        
        let customMutation = """
        query SendMessage($chatId: String!, $message: String!) {
          sendMessage(chatId: $chatId, message: $message) {
            id
            chatId
            content
            isUser
            likeStatus
            isBookmarked
          }
        }
        """
        
        let request = GraphQLRequest<SendMessageResponse>(
            document: customMutation,
            variables: ["chatId": chatId, "message": message],
            responseType: SendMessageResponse.self
        )
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                let messageData = response.sendMessage
                print("Message sent successfully: \(messageData)")
                self.messages.append(ChatMessage(
                    id: messageData.id ?? "",
                    chatId: messageData.chatId,
                    content: messageData.content,
                    isUser: messageData.isUser
                ))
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
        
        isLoadingMessages = false
    }
    
    func fetchMessagesForChat(chatId: String) async {
        let request = GraphQLRequest<ChatMessage>.list(ChatMessage.self, where: ChatMessage.keys.chatId == chatId)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let messages):
                print("Messages fetched successfully for chat \(chatId): \(messages)")
                self.messages.append(contentsOf: messages)
            case .failure(let error):
                print("Failed to fetch messages for chat \(chatId): \(error)")
                self.errorMessage = "Failed to fetch messages: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch messages for chat \(chatId): \(error)")
            self.errorMessage = "Failed to fetch messages: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func fetchSavedMessages() async {
        let request = GraphQLRequest<ChatMessage>.list(ChatMessage.self, where: ChatMessage.keys.isBookmarked == true)
        
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let messages):
                print("Messages fetched successfully: \(messages)")
                self.bookmarkedMessages.append(contentsOf: messages)
            case .failure(let error):
                print("Failed to fetch messages: \(error)")
                self.errorMessage = "Failed to fetch messages: \(error)"
            }
        } catch let error as APIError {
            print("Failed to fetch messages: \(error)")
            self.errorMessage = "Failed to fetch messages: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
    
    func addSavedMessage(message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .create(message))
            switch result {
            case .success(let savedMessage):
                print("Message created successfully: \(savedMessage)")
                bookmarkedMessages.append(savedMessage)
            case .failure(let error):
                print("Failed to create message: \(error)")
                self.errorMessage = "Failed to create message: \(error)"
            }
        } catch let error as APIError {
            print("Failed to create message: \(error)")
            self.errorMessage = "Failed to create message: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
    }
    
    func updateMessage(message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .update(message))
            switch result {
            case .success(let updatedMessage):
                print("Successfully updated user: \(updatedMessage)")
                if let index = self.messages.firstIndex(where: { $0.id == updatedMessage.id }) {
                    // Update the message at the found index
                    self.messages[index] = updatedMessage
                }
            case .failure(let error):
                print("Failed to update user: \(error)")
                self.errorMessage = "Failed to update user: \(error)"
            }
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
        
        isLoading = false
    }
}

struct SendMessageResponse: Decodable {
    
    struct SendMessage: Decodable {
        let id: String?
        let chatId: String
        let content: String
        let isUser: Bool
    }
    let sendMessage: SendMessage
}
