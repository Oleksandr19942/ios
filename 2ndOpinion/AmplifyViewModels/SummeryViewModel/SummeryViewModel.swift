//
//  SummeryViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.07.2025.
//


import Amplify
import Foundation

@MainActor
class SummeryViewModel: ObservableObject {
    @Published var summaries: [String: String] = [:]
    @Published var isLoading: Bool = false
    
    func fetchSummeryInChat(chatId: String, messageId: String? = nil, from: Date? = nil, to: Date? = nil) async throws -> SummeryInChat? {
        isLoading = true
        defer {
            isLoading = false
        }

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

        struct CreateSummaryInChatResponse: Decodable {
            let createSummaryInChat: SummeryInChat
        }

        let request = GraphQLRequest<CreateSummaryInChatResponse>(
            document: mutation,
            variables: variables,
            responseType: CreateSummaryInChatResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                let summary = response.createSummaryInChat
                print("✅ Created summary with id:", summary.id)
                if let messageId = messageId, let text = summary.summary {
                    DispatchQueue.main.async {
                        self.summaries[messageId] = text
                    }
                }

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



//onSummaryTap: {
//    Task {
//        do {
//            if let chatId = chatViewModel.chat?.id {
//                if let summary = try await summeryViewModel.fetchSummeryInChat(chatId: chatId, messageId: message.id) {
//                    if let summaryText = summary.summary {
//                        chatViewModel.insertSummaryMessage(chatId: chatId, messageId: message.id, summaryText: summaryText)
//                    }
//                }
//            }
//        } catch {
//            print("❌ Summary fetch failed:", error.localizedDescription)
//        }
//    }
//},
