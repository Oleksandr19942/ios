//
//  ChatViewModel+ChatOperations.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//


import Foundation
import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func createAndSetupChat(for userID: String) async {
        if let current = self.chat,
           current.userId == userID,
           messagesData.isEmpty {
            return
        }

        if let existingEmptyChat = chats.first(where: { chat in
            chat.userId == userID &&
            messagesData.filter { $0.chatId == chat.id }.isEmpty &&
            (chat.topic?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        }) {
            await switchToChat(existingEmptyChat)
            return
        }
        resetProcessingStateForNewChat()
        guard await createChat(for: userID) != nil else { return }
        startListening()
    }
    
    func switchToChat(_ chat: ChatData, skip: Bool = true) async {
        if skip && self.chat?.id == chat.id { return }
        UserDefaults.standard.lastActiveChatId = chat.id
        self.chat = chat
        isSendingMessage = false
        isLoadingMessages = false
        stopListening()
        resetCurrentChat()
        await fetchMessagesForChat(chatId: chat.id)
        startListening()
        withAnimation(.easeInOut(duration: 0.5)) {
            self.showMenu = false
        }
    }
    
    @discardableResult
    func createChat(for userID: String) async -> ChatData? {
        guard let ownerId = await getOwnerId() else {
            Crashlytics.crashlytics().log("createChat failed: no logged in user")
            print("No logged in user")
            self.errorMessage = "No logged in user"
            return nil
        }

        let newChat = Chat(userId: userID, owner: ownerId)

        do {
            let result = try await Amplify.API.mutate(request: .create(newChat))
            switch result {
            case .success(let createdChat):
                print("Chat created successfully for userID: \(userID)")
                let newChatData = ChatData(from: createdChat)
                let storedChat = await saveChatState(newChatData, makeActive: true)
                return storedChat
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to create chat: \(error.localizedDescription)")
                Crashlytics.crashlytics().record(error: error)
                self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
                return nil
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().log("APIError in createChat: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            self.errorMessage = "Failed to create chat: \(error.localizedDescription)"
            return nil
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in createChat: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            self.errorMessage = "Unexpected error occurred."
            return nil
        }
    }
    
    func deleteChat(_ chat: ChatData, for userID: String? = nil, shouldCreateNew: Bool = true) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let chatForAPI = Chat(
                     id: chat.id,
                     topic: chat.topic,
                     userId: chat.userId,
                     createdAt: chat.createdAt?.temporalDateTime,
                     owner: chat.owner,
                     updatedAt: chat.updatedAt?.temporalDateTime)
            
            let request = GraphQLRequest<Chat>.delete(chatForAPI)
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let deletedChat):
                print("✅ Chat deleted successfully: \(deletedChat)")
                if let index = chats.firstIndex(where: { $0.id == chat.id }) {
                    chats.remove(at: index)
                }
                if shouldCreateNew, let userID = userID {
                    await createAndSetupChat(for: userID)
                }
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to delete chat: \(error.errorDescription)")
                Crashlytics.crashlytics().record(error: error)
                self.errorMessage = "Failed to delete chat: \(error.errorDescription)"
            }
        } catch let apiError as APIError {
            Crashlytics.crashlytics().log("APIError in deleteChat: \(apiError.errorDescription)")
            Crashlytics.crashlytics().record(error: apiError)
            self.errorMessage = "Unable to delete chat: \(apiError.errorDescription)"
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in deleteChat: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            self.errorMessage = "An unexpected error occurred. Please try again."
        }
    }
    
    func deleteChatHandling(_ chat: ChatData, createdUserID: String?) async {
        if chat.id == self.chat?.id, let createdUserID {
            await deleteChat(chat, for: createdUserID)
        } else {
            await deleteChat(chat, shouldCreateNew: false)
        }
    }
    
    func updateChatTopic(chatId: String, newTopic: String) async {
        guard let index = chats.firstIndex(where: { $0.id == chatId }) else { return }
        let oldTopic = chats[index].topic
        chats[index].topic = newTopic
        if chat?.id == chatId {
            chat?.topic = newTopic
        }
        _ = await saveChatState(chats[index])
        var chatToUpdate = Chat(
            id: chats[index].id,
            topic: chats[index].topic,
            userId: chats[index].userId,
            createdAt: chats[index].createdAt?.temporalDateTime,
            owner: chats[index].owner,
            updatedAt: chats[index].updatedAt?.temporalDateTime
        )
        chatToUpdate.owner = nil

        do {
            let result = try await Amplify.API.mutate(request: .update(chatToUpdate))
            switch result {
            case .success(let chatFromBackend):
                chats[index].topic = chatFromBackend.topic ?? newTopic
                if chat?.id == chatId {
                    chat?.topic = chatFromBackend.topic ?? newTopic
                }
                _ = await saveChatState(chats[index])
            case .failure(let error):
                Crashlytics.crashlytics().log("Failed to update chat topic: \(error.localizedDescription)")
                Crashlytics.crashlytics().record(error: error)
                chats[index].topic = oldTopic
                if chat?.id == chatId {
                    chat?.topic = oldTopic
                }
                _ = await saveChatState(chats[index])
            }
        } catch {
            Crashlytics.crashlytics().log("Unexpected error in updateChatTopic: \(error.localizedDescription)")
            Crashlytics.crashlytics().record(error: error)
            chats[index].topic = oldTopic
            if chat?.id == chatId {
                chat?.topic = oldTopic
            }
            _ = await saveChatState(chats[index])
        }
    }
    
    private func resetProcessingStateForNewChat() {
        isSendingMessage = false
        isLoadingMessages = false
        isTextAnimating = false
        showMenu = false
        resetCurrentChat()
        stopListening()
    }
}
