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
           await isDraftChat(current, loadedMessages: messagesData) {
            return
        }

        if let existingDraftChat = await findExistingDraftChat(for: userID, excluding: chat?.id) {
            await switchToChat(existingDraftChat)
            return
        }
        resetProcessingStateForNewChat()
        guard await createChat(for: userID) != nil else { return }
        startListening()
    }
    
    func switchToChat(_ chat: ChatData, skip: Bool = true, waitForMessages: Bool = false) async {
        if skip && self.chat?.id == chat.id { return }
        let previousChatId = self.chat?.id
        if let previousChatId, previousChatId == streamingChatId {
            moveCurrentStreamToBackground(for: previousChatId)
        } else if streamTask != nil || streamingAssistantMessageId != nil || isLoadingMessages {
            stopMessageStream()
        }
        UserDefaults.standard.lastActiveChatId = chat.id
        self.chat = chat
        isLoadingMessages = false
        showHTTPErrorView = false
        stopListening()
        resetCurrentChat(cancelStreaming: false)

        let targetChatId = chat.id

        if let cachedMessages = try? await localCache.fetchMessages(forChatId: targetChatId),
           self.chat?.id == targetChatId {
            let normalizedCachedMessages = normalizedMessagesForDisplay(cachedMessages)
            messagesData = normalizedCachedMessages.chronologicallyOrdered()
            if normalizedCachedMessages.isEmpty {
                clearStoredAIResponseID(for: targetChatId)
            }
        }

        restoreBackgroundStreamIfNeeded(for: chat.id)
        startListening()

        switchChatRefreshTask?.cancel()
        let refreshTask = Task { [weak self] in
            guard let self = self else { return }
            await self.fetchMessagesForChat(
                chatId: targetChatId,
                reset: true,
                applyOnlyIfActiveChat: true
            )
            await MainActor.run {
                if self.chat?.id == targetChatId {
                    self.restoreBackgroundStreamIfNeeded(for: targetChatId)
                }
            }
        }
        switchChatRefreshTask = refreshTask
        if waitForMessages {
            await refreshTask.value
        }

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
                clearStoredAIResponseID(for: chat.id)
                removePinnedState(for: chat)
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

    func generateChatTitleIfNeeded(chatId: String) async {
        let trimmedChatId = chatId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedChatId.isEmpty else { return }

        let currentTopic = chat?.id == trimmedChatId
            ? chat?.topic?.trimmingCharacters(in: .whitespacesAndNewlines)
            : chats.first(where: { $0.id == trimmedChatId })?.topic?.trimmingCharacters(in: .whitespacesAndNewlines)

        guard currentTopic?.isEmpty != false else { return }

        let request = GraphQLRequest<String>(
            document: """
            mutation GenerateChatTitle($chatId: String!) {
              generateChatTitle(chatId: $chatId)
            }
            """,
            variables: ["chatId": trimmedChatId],
            responseType: String.self,
            decodePath: "generateChatTitle"
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let generatedTitle):
                let normalizedTitle = normalizedGeneratedChatTitle(from: generatedTitle)
                guard !normalizedTitle.isEmpty else { return }

                if chat?.id == trimmedChatId,
                   chats.contains(where: { $0.id == trimmedChatId }) == false,
                   let currentChat = chat {
                    chats.insert(currentChat, at: 0)
                }

                if let index = chats.firstIndex(where: { $0.id == trimmedChatId }) {
                    chats[index].topic = normalizedTitle
                    chats[index].updatedAt = Date()
                    do {
                        try await localCache.saveChat(chats[index])
                    } catch {
                        Crashlytics.crashlytics().record(error: error)
                        Crashlytics.crashlytics().log("Failed to save generated chat title to local cache: \(error.localizedDescription)")
                    }
                }

                if chat?.id == trimmedChatId {
                    chat?.topic = normalizedTitle
                    chat?.updatedAt = Date()
                    if let chat {
                        do {
                            try await localCache.saveChat(chat)
                        } catch {
                            Crashlytics.crashlytics().record(error: error)
                            Crashlytics.crashlytics().log("Failed to save current chat generated title to local cache: \(error.localizedDescription)")
                        }
                    }
                }

                print("generateChatTitle applied: chatId=\(trimmedChatId), title=\(normalizedTitle)")

            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("generateChatTitle GraphQL error: \(error.localizedDescription)")
                print("generateChatTitle GraphQL error: \(String(describing: error))")
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("generateChatTitle unexpected error: \(error.localizedDescription)")
            print("generateChatTitle unexpected error: \(String(describing: error))")
        }
    }

    private func normalizedGeneratedChatTitle(from rawValue: String) -> String {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        if let data = trimmed.data(using: .utf8),
           let object = try? JSONSerialization.jsonObject(with: data) {
            if let nestedTitle = object as? String {
                return stripWrappingQuotes(from: nestedTitle)
            }
            if let dictionary = object as? [String: Any],
               let nestedTitle = dictionary["generateChatTitle"] as? String {
                return stripWrappingQuotes(from: nestedTitle)
            }
        }

        return stripWrappingQuotes(from: trimmed)
    }

    private func stripWrappingQuotes(from value: String) -> String {
        var normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)

        while normalized.count >= 2,
              normalized.hasPrefix("\""),
              normalized.hasSuffix("\"") {
            normalized.removeFirst()
            normalized.removeLast()
            normalized = normalized.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        return normalized
    }
    
    private func resetProcessingStateForNewChat() {
        isLoadingMessages = false
        showMenu = false
        resetCurrentChat()
        stopListening()
    }

    private func isDraftChat(_ chat: ChatData, loadedMessages: [ChatDataMessage]? = nil) async -> Bool {
        let trimmedTopic = chat.topic?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard trimmedTopic.isEmpty else { return false }

        if self.chat?.id == chat.id, isLoadingPagination {
            return false
        }

        if let loadedMessages = loadedMessages {
            return loadedMessages.filter { $0.chatId == chat.id }.isEmpty
        }

        let cachedMessages = (try? await localCache.fetchMessages(forChatId: chat.id)) ?? []
        return cachedMessages.isEmpty
    }

    private func findExistingDraftChat(for userID: String, excluding excludedChatID: String? = nil) async -> ChatData? {
        for chat in chats where chat.userId == userID {
            if let excludedChatID, chat.id == excludedChatID {
                continue
            }

            if await isDraftChat(chat) {
                return chat
            }
        }

        return nil
    }
}
