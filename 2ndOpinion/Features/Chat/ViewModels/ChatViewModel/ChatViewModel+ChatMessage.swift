//
//  ChatViewModel+ChatMessage.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 10.11.2024.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func fetchMessagesForChat(
        chatId: String,
        limit: Int = 300,
        reset: Bool = false,
        applyOnlyIfActiveChat: Bool = false
    ) async {
        isLoadingPagination = true
        errorMessage = nil

        do {
            let (fetchedMessages, newNextToken) = try await repository.fetchMessages(
                forChatId: chatId,
                limit: limit,
                nextToken: reset ? nil : nextToken
            )
            
            if applyOnlyIfActiveChat, self.chat?.id != chatId {
                isLoadingPagination = false
                return
            }

            nextToken = newNextToken

            if reset {
                messagesData = fetchedMessages
            } else {
                for fetchedMessage in fetchedMessages {
                    if let existingIndex = messagesData.firstIndex(where: { $0.id == fetchedMessage.id }) {
                        let existing = messagesData[existingIndex]
                        if fetchedMessage.summary == nil, let existingSummary = existing.summary {
                            fetchedMessage.summary = existingSummary
                        }
                        messagesData[existingIndex] = fetchedMessage
                    } else {
                        messagesData.append(fetchedMessage)
                    }
                }
            }
            messagesData = normalizedMessagesForDisplay(messagesData)

            let chatMessages = messagesData.filter { $0.chatId == chatId }
            try? await localCache.replaceMessages(forChatId: chatId, with: chatMessages)

        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to fetch messages for chat. Error: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }

        isLoadingPagination = false
    }

    func fetchSavedMessages(userID: String) async -> [SavedItem] {
        guard !userID.isEmpty else { return [] }

        isLoading = true
        defer { isLoading = false }

        let items = await repository.fetchSavedMessages(userID: userID)

        self.savedItems = items
        return items
    }
    
    func removeSavedMessage(message: ChatMessage) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .delete(message))
            switch result {
            case .success(let deletedMessage):
                print("Message deleted successfully: \(deletedMessage)")
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to remove saved message. Error: \(error)")
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove saved message. APIError: \(error.errorDescription)")
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove saved message. Error: \(error.localizedDescription)")
        }
        isLoading = false
    }
    
    func removeNote(_ note: Note) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.mutate(request: .delete(note))
            switch result {
            case .success(let deletedNote):
                print("Note deleted successfully: \(deletedNote)")
                savedItems.removeAll { item in
                    if case .note(let n) = item, n.id == note.id {
                        return true
                    }
                    return false
                }
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to remove note. Error: \(error)")
            }
        } catch let error as APIError {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove note. APIError: \(error.errorDescription)")
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to remove note. Error: \(error.localizedDescription)")
        }
        isLoading = false
    }
}
