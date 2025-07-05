//
//  SummeryViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//


import Amplify
import Foundation

struct SummeryInChatResponse: Decodable {
    let listSummeryInChatByChatIdAndCreatedAt: SummeryInChatList?

    struct SummeryInChatList: Decodable {
        let items: [SummeryInChat]
    }
}

@MainActor
class SummeryViewModel: ObservableObject {
    func fetchSummeryInChat(chatId: String, messageId: String) async throws -> SummeryInChat? {
        print("Fetching summary for chatId:", chatId, "and messageId:", messageId)

        let query = """
        query createSummaryInChat($chatId: ID!) {
          listSummeryInChatByChatIdAndCreatedAt(chatId: $chatId, sortDirection: DESC) {
            items {
              id
              chatId
              from
              to
              summary
              createdAt
              owner
              updatedAt
            }
          }
        }
        """

        let variables = ["chatId": chatId]
        let request = GraphQLRequest<SummeryInChatResponse>(
            document: query,
            variables: variables,
            responseType: SummeryInChatResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                print("GraphQL response:", response)
                guard let items = response.listSummeryInChatByChatIdAndCreatedAt?.items else {
                    print("No items found for chatId: \(chatId)")
                    return nil
                }
                print("Items count:", items.count)
                if let found = items.first(where: { $0.id == messageId }) {
                    print("Found summary with id:", found.id)
                    return found
                } else {
                    print("No summary with messageId: \(messageId) found in items.")
                    return nil
                }
            case .failure(let error):
                print("GraphQL error: \(error)")
                throw error
            }
        } catch {
            print("Unexpected error: \(error)")
            throw error
        }
    }
}
