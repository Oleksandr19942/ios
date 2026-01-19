//
//  NoteViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.12.2025.
//

import Amplify
import SwiftUI
import FirebaseCrashlytics

@MainActor
class NoteViewModel: ObservableObject {
    @Published var searchNoteResults: [UnifiedNoteType] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func searchNotes(query: String? = nil, userId: String, limit: Int? = nil) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let searchNotesQuery = """
            query SearchNotes($query: String, $userId: String!, $limit: Int) {
                searchNotes(query: $query, userId: $userId, limit: $limit) {
                id
                userId
                content
                createdAt
                owner
                chatId
                isUser
                likeStatus
                isBookmarked
                files {
                    link
                    name
                    thumbnail
                    avatar
                    type
                }
                links
                medicalRecords
                medication
                summary {
                    id
                    title
                    createdAt
                }
                originalId
                }
            }
            """
        
        var variables: [String: Any] = ["userId": userId]
        if let query = query { variables["query"] = query }
        if let limit = limit { variables["limit"] = limit }
        
        let request = GraphQLRequest<SearchNotesResponse>(
            document: searchNotesQuery,
            variables: variables,
            responseType: SearchNotesResponse.self
        )
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                let notes = response.searchNotes ?? []
                if let q = query, !q.isEmpty {
                    self.searchNoteResults = notes.filter { note in
                        note.content?.lowercased().contains(q.lowercased()) ?? false
                    }
                } else {
                    self.searchNoteResults = []
                }
            case .failure(let apiError):
                self.errorMessage = "Error: \(apiError.localizedDescription)"
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("Search notes failed: \(apiError.localizedDescription)")
            }
        } catch {
            self.errorMessage = "Unexpected error: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in searchNotes: \(error.localizedDescription)")
        }
    }
}
