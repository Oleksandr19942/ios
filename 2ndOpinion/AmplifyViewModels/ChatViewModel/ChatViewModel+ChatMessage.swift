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
    func sendMessage(chatId: String, message: String?, userId: String, files: [String]? = nil, medicalRecords: [String]? = nil, originalId: String? = nil) async {
        isLoadingMessages = true
        isSendingMessage = true
        errorMessage = nil
        do {
            let _ = try await repository.sendMessage(chatId: chatId, message: message, userId: userId, files: files, medicalRecords: medicalRecords, originalId: originalId)
            print("✅ Message sent successfully")
        } catch let apiError as APIError {
            switch apiError {
            case .networkError(let description, _, _):
                print("🌐 Network error: \(description)")
                errorMessage = "Network connection failed. Please check your Internet."
                showConnectionFailedView = true
            case .httpStatusError(let statusCode, _):
                print("🚫 HTTP error with status code: \(statusCode)")
                errorMessage = "Server error (\(statusCode)). Please try again."
                showHTTPErrorView = true
            case .unknown(let description, _, _):
                print("❓ Unknown error: \(description)")
                errorMessage = description
                
            case .invalidConfiguration(let description, _, _):
                print("⚙️ Invalid configuration: \(description)")
                errorMessage = description
                
            case .invalidURL(let description, _, _):
                print("🔗 Invalid URL: \(description)")
                errorMessage = description
                
            case .operationError(let description, _, _):
                print("⚙️ Operation error: \(description)")
                errorMessage = description
                
            case .pluginError(let amplifyError):
                print("🧩 Plugin error: \(amplifyError)")
                errorMessage = amplifyError.errorDescription
                
            @unknown default:
                print("⚠️ Unhandled APIError: \(apiError)")
                errorMessage = "Unexpected API error occurred."
            }
            
            isLoadingMessages = false
            isSendingMessage = false
        } catch {
            print("❌ General error: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            isLoadingMessages = false
            isSendingMessage = false
        }
    }

    func fetchMessagesForChat(chatId: String, limit: Int = 30, reset: Bool = false) async {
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
            print("✅ Завантажено \(fetchedMessages.count) повідомлень (разом: \(messagesData.count))")

        } catch {
            print("❌ Не вдалося завантажити повідомлення: \(error.localizedDescription)")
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
        self.bookmarkedMessagesData = items.compactMap {
            if case let .message(msg) = $0 { return msg } else { return nil }
        }
        return items
    }
    

    func addSavedMessage(message: Note, userID: String) async {
        addSavedMessageIsLoading = true
        errorMessage = nil
        
        do {
            var noteToSave = message
            noteToSave.userId = userID

            let result = try await Amplify.API.mutate(request: .create(noteToSave))
            switch result {
            case .success(let savedMessage):
                await MainActor.run {
                    self.savedMessagesNote.append(savedMessage)
                    self.savedItems.append(.note(savedMessage))
                }
                print("✅ Note created for user \(userID): \(savedMessage)")
            case .failure(let error):
                print("❌ Failed to create note: \(error)")
                await MainActor.run { self.errorMessage = "Failed to create note: \(error)" }
            }
        } catch {
            print("❌ Unexpected error: \(error)")
            await MainActor.run { self.errorMessage = "Unexpected error: \(error)" }
        }

        await MainActor.run { addSavedMessageIsLoading = false }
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
                print("Failed to delete message: \(error)")
                self.errorMessage = "Failed to delete message: \(error)"
            }
        } catch let error as APIError {
            print("Failed to delete message: \(error)")
            self.errorMessage = "Failed to delete message: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Unexpected error occurred."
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
                print("Failed to delete note: \(error)")
                self.errorMessage = "Не вдалося видалити нотатку: \(error)"
            }
        } catch let error as APIError {
            print("Failed to delete note: \(error)")
            self.errorMessage = "Не вдалося видалити нотатку: \(error)"
        } catch {
            print("Unexpected error: \(error)")
            self.errorMessage = "Сталася неочікувана помилка."
        }
        
        isLoading = false
    }

}
