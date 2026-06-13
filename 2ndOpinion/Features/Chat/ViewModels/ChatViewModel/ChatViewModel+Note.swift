//
//  ChatViewModel+Note.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.12.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func addSavedMessage(message: Note, userID: String) async {
        addSavedMessageIsLoading = true
        defer { addSavedMessageIsLoading = false }
        errorMessage = nil

        let document = """
        mutation CreateNoteWithFiles($userId: ID!, $content: String, $files: [String]) {
          createNoteWithFiles(userId: $userId, content: $content, files: $files) {
            id
            userId
            content
            files {
              fileId
              link
              name
              thumbnail
              avatar
              type
              kind
              informationType
              structuredInformation
              description
            }
            createdAt
            updatedAt
            owner
          }
        }
        """

        var variables: [String: Any] = [
            "userId": userID,
            "content": message.content ?? ""
        ]
        if let files = message.files, !files.isEmpty {
            let normalizedFiles: [String] = files.compactMap { file in
                guard let link = file?.link,
                      let storageKey = S3StorageFileReference.storageKey(from: link) else {
                    return nil
                }
                return storageKey
            }
            if !normalizedFiles.isEmpty {
                variables["files"] = normalizedFiles
            }
        }

        let request = GraphQLRequest<NoteResponse>(
            document: document,
            variables: variables,
            responseType: NoteResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let response):
                if let index = self.savedItems.firstIndex(where: {
                    if case let .note(note) = $0 { return note.id == message.id }
                    else { return false }
                }) {
                    let updatedNote = Note(
                        id: response.id ?? message.id,
                        userId: message.userId,
                        content: response.content ?? message.content,
                        files: response.files ?? message.files,
                        createdAt: response.createdAt ?? message.createdAt,
                        owner: response.owner ?? message.owner,
                        updatedAt: response.updatedAt ?? message.updatedAt
                    )
                    self.savedItems[index] = .note(updatedNote)
                }
                let _ = await fetchSavedMessages(userID: userID)

            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in addSavedMessage: \(error.localizedDescription)")
                self.errorMessage = "Failed to create note: \(error)"
            }

        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in addSavedMessage: \(error.localizedDescription)")
            self.errorMessage = "Unexpected error: \(error)"
        }
    }
}
