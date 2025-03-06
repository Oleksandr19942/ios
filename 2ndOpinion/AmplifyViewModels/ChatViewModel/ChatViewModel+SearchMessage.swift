//
//  ChatViewModel+SearchMessage.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 03.02.2025.
//

import Amplify
import Foundation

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
                DispatchQueue.main.async {
                    self.searchResults = response.searchChatMessages ?? []
                }
                print("Search found \(self.searchResults.count) messages in chat.")
                for message in self.searchResults {
                    print("Message ID: \(message.id), Content: \(message.content)")
                }
            case .failure(let apiError):
                DispatchQueue.main.async {
                    self.errorMessage = "Error: \(apiError.localizedDescription)"
                    self.searchResults = []
                }
                print("Failed to fetch messages: \(apiError)")
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Unexpected error: \(error.localizedDescription)"
                self.searchResults = []
            }
            print("Unexpected error: \(error)")
        }
    }
}

struct SearchChatMessagesResponse: Codable {
    let searchChatMessages: [ChatMessage]?
}
