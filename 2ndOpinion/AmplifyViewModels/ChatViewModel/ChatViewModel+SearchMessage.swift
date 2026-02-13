//
//  ChatViewModel+SearchMessage.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 03.02.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func searchChatMessages(chatId: String, query: String? = nil, limit: Int? = nil) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let searchQueryDocument = """
        query SearchChatMessages($chatId: String!, $query: String, $limit: Int) {
            searchChatMessages(chatId: $chatId, query: $query, limit: $limit) {
                id
                chatId
                content
                createdAt
            }
        }
        """
        
        var variables: [String: Any] = ["chatId": chatId]
        if let query = query { variables["query"] = query }
        if let limit = limit { variables["limit"] = limit }
        
        let request = GraphQLRequest<SearchChatMessagesResponse>(
            document: searchQueryDocument,
            variables: variables,
            responseType: SearchChatMessagesResponse.self
        )
        
        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                let messages = response.searchChatMessages ?? []
                if let q = query, !q.isEmpty {
                    self.searchResults = messages.filter { message in
                        message.content?.lowercased().contains(q.lowercased()) ?? false
                    }
                } else {
                    self.searchResults = []
                }
            case .failure(let apiError):
                self.errorMessage = "Error: \(apiError.localizedDescription)"
                self.searchResults = []
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("GraphQL error in searchChatMessages: \(apiError.localizedDescription)")
            }
        } catch {
            self.errorMessage = "Unexpected error: \(error.localizedDescription)"
            self.searchResults = []
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in searchChatMessages: \(error.localizedDescription)")
        }
    }

    func orderedSearchResultIds() -> [String] {
        let searchResultIds = Set(searchResults.map { $0.idForScroll })
        return messagesData
            .map(\.id)
            .filter { searchResultIds.contains($0) }
    }

    func orderedSavedSearchResultIds(noteResults: [UnifiedNoteType]) -> [String] {
        let searchResultIds = Set(noteResults.map { $0.idForScroll })
        return savedItems
            .map { item in
                switch item {
                case .message(let message):
                    return message.id
                case .note(let note):
                    return note.id
                }
            }
            .filter { searchResultIds.contains($0) }
    }

    func searchResultScrollTargetId(
        at index: Int,
        isSavedMessages: Bool,
        noteResults: [UnifiedNoteType]
    ) -> String? {
        let orderedIds = isSavedMessages
            ? orderedSavedSearchResultIds(noteResults: noteResults)
            : orderedSearchResultIds()
        guard index >= 0, index < orderedIds.count else { return nil }
        return orderedIds[index]
    }

    func canGoToPreviousSearchResult(selectedIndex: Int?) -> Bool {
        guard let selectedIndex else { return false }
        return selectedIndex > 0
    }

    func canGoToNextSearchResult(selectedIndex: Int?, resultsCount: Int) -> Bool {
        guard let selectedIndex else { return false }
        return selectedIndex < resultsCount - 1
    }

    func previousSearchResultIndex(current: Int?, resultsCount: Int) -> Int? {
        guard resultsCount > 0 else { return nil }
        guard let current else { return 0 }
        return max(0, current - 1)
    }

    func nextSearchResultIndex(current: Int?, resultsCount: Int) -> Int? {
        guard resultsCount > 0 else { return nil }
        guard let current else { return resultsCount - 1 }
        return min(resultsCount - 1, current + 1)
    }
}

struct SearchChatMessagesResponse: Codable {
    let searchChatMessages: [ChatMessage]?
}
