//
//  ChatViewModel+Note.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.12.2025.
//

import Foundation
import Amplify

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
            variables["files"] = files.compactMap { $0?.link }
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


            case .failure(let error):
                print("❌ Failed to create note via custom mutation: \(error)")
                self.errorMessage = "Failed to create note: \(error)"
            }

        } catch {
            print("❌ Unexpected error: \(error)")
            self.errorMessage = "Unexpected error: \(error)"
        }
    }
}
