//
//  ChatViewModel+SearchChat.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension ChatViewModel {
    func searchChats(query: String? = nil, limit: Int? = 50, userId: String) async throws {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil

        let document = """
        query SearchChats($query: String, $limit: Int, $userId: String!) {
          searchChats(query: $query, limit: $limit, userId: $userId) {
            id
            topic
            userId
            createdAt
            updatedAt
            owner
          }
        }
        """

        var variables: [String: Any] = ["userId": userId]
        if let query = query, !query.isEmpty { variables["query"] = query }
        if let limit = limit { variables["limit"] = limit }

        let request = GraphQLRequest<SearchChatsResponse>(
            document: document,
            variables: variables,
            responseType: SearchChatsResponse.self
        )

        let result = try await Amplify.API.query(request: request)

        switch result {
        case .success(let response):
            let chatDataArray = response.searchChats.map { ChatData(from: $0) }
            chats = chatDataArray.sorted {
                ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast)
            }
            
            print("✅ Found \(response.searchChats.count) chats")
        case .failure(let error):
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("GraphQL error in searchChats: \(error.localizedDescription)")
        }
    }

    struct SearchChatsResponse: Decodable {
        let searchChats: [Chat]
    }
}

