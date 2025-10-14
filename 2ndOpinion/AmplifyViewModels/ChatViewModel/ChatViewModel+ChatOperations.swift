//
//  ChatViewModel+ChatOperations.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//


import Foundation
import Amplify

@MainActor
extension ChatViewModel {
    func createAndSetupChat(for userID: String, userName: String?, topic: String? = nil) async {
        showMenu = false
        resetCurrentChat()
        stopListening()
        await createChat(for: userID, topic: topic)
        guard let chat = chat else { return }
        await fetchMessagesForChat(chatId: chat.id)
        if let userName = userName {
            addInitialMessagesIfFirstLaunch(userName: userName)
        }
        startListening()
    }
    
    func createChat(for userID: String, topic: String? = nil) async {
        var newChat = Chat(userId: userID)
        newChat.topic = topic

        do {
            let result = try await Amplify.API.mutate(request: .create(newChat))
            switch result {
            case .success(let createdChat):
                print("Chat created successfully for userID: \(userID) with topic: \(topic ?? "none")")
                self.chat = ChatData(from: createdChat)
                DispatchQueue.main.async { [weak self] in
                    self?.allChats.append(createdChat)
                }
            case .failure(let error):
                print("Failed to create chat: \(error)")
                self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
            }
        } catch let error as APIError {
            print("API error during chat creation: \(error.localizedDescription)")
            self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
        } catch {
            print("Unexpected error during chat creation: \(error)")
            self.errorMessage = "Unexpected error occurred."
        }
    }
    
    func deleteChat(
        _ chat: Chat,
        for userID: String? = nil,
        userName: String? = nil,
        topic: String? = nil,
        shouldCreateNew: Bool = true
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let request = GraphQLRequest<Chat>.delete(chat)
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let deletedChat):
                print("✅ Chat deleted successfully: \(deletedChat)")
                if let index = allChats.firstIndex(where: { $0.id == chat.id }) {
                    allChats.remove(at: index)
                }
                if shouldCreateNew, let userID = userID {
                    await createAndSetupChat(for: userID, userName: userName, topic: topic)
                }
            case .failure(let error):
                print("❌ Failed to delete chat: \(error)")
                self.errorMessage = "Failed to delete chat: \(error.errorDescription)"
            }
        } catch let apiError as APIError {
            print("❌ API error while deleting chat: \(apiError)")
            self.errorMessage = "Unable to delete chat: \(apiError.errorDescription)"
        } catch {
            print("❌ Unexpected error: \(error)")
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
    }
    
    func deleteChatHandling(_ chat: Chat, createdUserID: String?, userName: String?) async {
        let currentCount = allChats.count
        let newTopic = "Chat \(currentCount + 1)"
        
        if chat.id == self.chat?.id, let createdUserID {
            await deleteChat(chat, for: createdUserID, userName: userName, topic: newTopic)
        } else {
            await deleteChat(chat, shouldCreateNew: false)
        }
    }
}
