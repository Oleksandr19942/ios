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
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]? = nil, medicalRecords: [String]? = nil, originalId: String? = nil) async {
        isLoadingMessages = true
        isSendingMessage = true
        errorMessage = nil
        do {
            let _ = try await repository.sendMessage(chatId: chatId, message: message, userId: userId, files: files, medicalRecords: medicalRecords, originalId: originalId)
            print("✅ Message sent successfully")
        } catch let apiError as APIError {
            Crashlytics.crashlytics().record(error: apiError)
            Crashlytics.crashlytics().log("Failed to send message. APIError: \(apiError.errorDescription)")
            switch apiError {
            case .networkError(let description, _, _):
                errorMessage = "Network connection failed. Please check your Internet."
                showConnectionFailedView = true
            case .httpStatusError(let statusCode, _):
                errorMessage = "Server error (\(statusCode)). Please try again."
                showHTTPErrorView = true
            case .unknown(let description, _, _):
                errorMessage = description
            case .invalidConfiguration(let description, _, _):
                errorMessage = description
            case .invalidURL(let description, _, _):
                errorMessage = description
            case .operationError(let description, _, _):
                errorMessage = description
            case .pluginError(let amplifyError):
                errorMessage = amplifyError.errorDescription
            @unknown default:
                errorMessage = "Unexpected API error occurred."
            }
            
            isLoadingMessages = false
            isSendingMessage = false
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to send message. Error: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            isLoadingMessages = false
            isSendingMessage = false
        }
    }

    func fetchMessagesForChat(chatId: String, limit: Int = 300, reset: Bool = false) async {
        isLoadingPagination = true
        errorMessage = nil

        do {
            let (fetchedMessages, newNextToken) = try await repository.fetchMessages(
                forChatId: chatId,
                limit: limit,
                nextToken: reset ? nil : nextToken
            )

            nextToken = newNextToken

            if reset {
                messagesData = fetchedMessages
            } else {
                let existingIDs = Set(messagesData.map { $0.id })
                let newMessages = fetchedMessages.filter { !existingIDs.contains($0.id) }
                messagesData.append(contentsOf: newMessages)
            }
            messagesData.sort { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }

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
