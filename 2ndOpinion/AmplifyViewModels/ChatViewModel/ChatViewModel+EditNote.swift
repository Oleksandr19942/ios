//
//  ChatViewModel+EditNote.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 26.01.2026.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func startEditing(item: SavedItem) {
        editingItem = item
        editNoteUser = item.content
    }

    func cancelEditing() {
        editingItem = nil
        editNoteUser = ""
    }

    func finishEditing() async {
        guard let item = editingItem else { return }

        isLoading = true
        errorMessage = nil

        switch item {
        case .note(var note):
            note.content = editNoteUser
            do {
                let result = try await Amplify.API.mutate(request: .update(note))
                switch result {
                case .success(let updatedNote):
                    print("✅ Note updated with id: \(updatedNote.id)")
                    if let index = savedItems.firstIndex(where: {
                        if case .note(let n) = $0 {
                            return n.id == updatedNote.id
                        }
                        return false
                    }) {
                        savedItems[index] = .note(updatedNote)
                    }
                case .failure(let apiError):
                    Crashlytics.crashlytics().record(error: apiError)
                    Crashlytics.crashlytics().log("Failed to update note: \(apiError.errorDescription)")
                    errorMessage = "API Error: \(apiError.errorDescription)"
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Unexpected error updating note: \(error.localizedDescription)")
                errorMessage = "Unexpected error: \(error.localizedDescription)"
            }

        case .message(let message):
            let updatedMessageForAPI = ChatMessage(
                id: message.id,
                chatId: message.chatId,
                userId: message.userId,
                content: editNoteUser,
                isUser: message.isUser,
                isBookmarked: message.isBookmarked,
                createdAt: message.createdAt?.temporalDateTime,
                owner: message.owner
            )

            do {
                let result = try await Amplify.API.mutate(request: .update(updatedMessageForAPI))
                switch result {
                case .success(let updatedFromAPI):
                    print("✅ Message updated with id: \(updatedFromAPI.id)")
                    let updatedMessageLocal = ChatDataMessage(chatMessage: updatedFromAPI)

                    if let index = savedItems.firstIndex(where: {
                        if case .message(let m) = $0 {
                            return m.id == updatedMessageLocal.id
                        }
                        return false
                    }) {
                        savedItems[index] = .message(updatedMessageLocal)
                    }


                case .failure(let apiError):
                    Crashlytics.crashlytics().record(error: apiError)
                    Crashlytics.crashlytics().log("Failed to update message: \(apiError.errorDescription)")
                    errorMessage = "API Error: \(apiError.errorDescription)"
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Unexpected error updating message: \(error.localizedDescription)")
                errorMessage = "Unexpected error: \(error.localizedDescription)"
            }
        }

        editingItem = nil
        editNoteUser = ""
        isLoading = false
    }
}
