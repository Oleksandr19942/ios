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
    func sendMessage(message: String, chatId: String) async {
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
