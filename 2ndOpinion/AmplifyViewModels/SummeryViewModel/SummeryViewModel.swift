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

import Amplify
import Foundation

@MainActor
class SummeryViewModel: ObservableObject {
    func fetchSummeryInChat(chatId: String, messageId: String? = nil, from: Date? = nil, to: Date? = nil) async throws -> SummeryInChat? {
        print("🔍 Fetching summary via createSummaryInChat for chatId:", chatId, "messageId:", messageId ?? "nil")

        let mutation = """
        mutation createSummaryInChat($chatId: String!, $messageId: String, $from: AWSDateTime, $to: AWSDateTime) {
          createSummaryInChat(chatId: $chatId, messageId: $messageId, from: $from, to: $to) {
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
        """


        var variables: [String: Any] = ["chatId": chatId]

        if let messageId = messageId {
            variables["messageId"] = messageId
        }

        if let from = from {
            variables["from"] = Temporal.DateTime(from).iso8601String
        }

        if let to = to {
            variables["to"] = Temporal.DateTime(to).iso8601String
        }

        let request = GraphQLRequest<SummeryInChat>(
            document: mutation,
            variables: variables,
            responseType: SummeryInChat.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let summary):
                print("✅ Fetched summary with id:", summary.id)
                return summary
            case .failure(let error):
                print("❌ GraphQL error:", error)
                throw error
            }
        } catch {
            print("⚠️ Unexpected error:", error)
            throw error
        }
    }
}
