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
                print("Search found \(self.searchResults.count) messages in chat.")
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
}

struct SearchChatMessagesResponse: Codable {
    let searchChatMessages: [ChatMessage]?
}
