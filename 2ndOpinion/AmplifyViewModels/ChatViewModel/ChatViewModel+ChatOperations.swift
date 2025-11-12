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
    func createAndSetupChat(for userID: String) async {
        if let current = self.chat,
           current.userId == userID,
           messagesData.isEmpty {
            return
        }

        if let existingEmptyChat = allChats.first(where: { chat in
            chat.userId == userID && (chat.topic?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        }) {
            await switchToChat(existingEmptyChat)
            return
        }
        showMenu = false
        resetCurrentChat()
        stopListening()
        await createChat(for: userID)
        startListening()
    }
    
    func createChat(for userID: String) async {
        let newChat = Chat(userId: userID)

        do {
            let result = try await Amplify.API.mutate(request: .create(newChat))
            switch result {
            case .success(let createdChat):
                print("Chat created successfully for userID: \(userID)")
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
                    await createAndSetupChat(for: userID)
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
    
    func deleteChatHandling(_ chat: Chat, createdUserID: String?) async {
        let currentCount = allChats.count
        let newTopic = "Chat \(currentCount + 1)"
        
        if chat.id == self.chat?.id, let createdUserID {
            await deleteChat(chat, for: createdUserID, topic: newTopic)
        } else {
            await deleteChat(chat, shouldCreateNew: false)
        }
    }
    
    func updateChatTopic(chatId: String, newTopic: String) async {
        guard let index = allChats.firstIndex(where: { $0.id == chatId }) else { return }
        let oldTopic = allChats[index].topic
        allChats[index].topic = newTopic
        if chat?.id == chatId {
            chat?.topic = newTopic
        }

        var chatToUpdate = allChats[index]
        chatToUpdate.owner = nil
        do {
            let result = try await Amplify.API.mutate(request: .update(chatToUpdate))
            switch result {
            case .success(let chatFromBackend):
                allChats[index].topic = chatFromBackend.topic ?? newTopic
                if chat?.id == chatId {
                    chat?.topic = chatFromBackend.topic ?? newTopic
                }
            case .failure(let error):
                print("❌ Failed to update chat topic: \(error)")
                allChats[index].topic = oldTopic
                if chat?.id == chatId {
                    chat?.topic = oldTopic
                }
            }
        } catch {
            print("❌ Unexpected error: \(error)")
            allChats[index].topic = oldTopic
            if chat?.id == chatId {
                chat?.topic = oldTopic
            }
        }
    }
}
