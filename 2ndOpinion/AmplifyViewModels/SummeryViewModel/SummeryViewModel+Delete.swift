//
//  SummeryViewModel+Delete.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 15.01.2026.
//

import Foundation
import Amplify
import FirebaseCrashlytics
import SwiftData

@MainActor
extension SummeryViewModel {
    func deleteSummary(
        summaryId: String,
        modelContext: ModelContext? = nil,
        chatViewModel: ChatViewModel? = nil,
        onSuccess: (() -> Void)? = nil
    ) async throws {
        isDeletingSummary = true
        deletingSummaryId = summaryId
        defer {
            isDeletingSummary = false
            deletingSummaryId = nil
        }

        let mutation = """
        mutation deleteSummaryInChat($summaryId: String!) {
          deleteSummaryInChat(summaryId: $summaryId)
        }
        """

        struct DeleteSummaryInChatResponse: Decodable {
            let deleteSummaryInChat: String
        }

        let request = GraphQLRequest<DeleteSummaryInChatResponse>(
            document: mutation,
            variables: ["summaryId": summaryId],
            responseType: DeleteSummaryInChatResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success:
                allSummaries.removeAll { $0.id == summaryId }
                if let chatViewModel {
                    chatViewModel.messagesData.removeAll { $0.summary?.id == summaryId }
                }
                if let modelContext {
                    let summaryCache = SummaryLocalCache(modelContext: modelContext)
                    try await summaryCache.deleteSummary(withId: summaryId)
                    let chatCache = ChatMessageLocalCache(modelContext: modelContext)
                    try await chatCache.clearSummary(withId: summaryId)
                }
                onSuccess?()
                
            case .failure(let error):
                print("❌ Failed to delete summary:", error)
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in deleteSummary: \(error.localizedDescription)")
                throw error
            }
        } catch {
            print("⚠️ Unexpected delete error:", error)
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in deleteSummary: \(error.localizedDescription)")
            throw error
        }
    }
}
