//
//  SummaryViewModel+Fetch.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.08.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics
import SwiftData

@MainActor
extension SummaryViewModel {
    func fetchSummaryInChat(chatId: String) async throws {
        isFetchingChatSummaries = true

        let mutation = """
        mutation CreateSummaryInChat($chatId: String!) {
          createSummaryInChat(chatId: $chatId) {
            \(SummeryInChatGraphQL.selectionSet)
          }
        }
        """

        struct CreateSummaryInChatResponse: Decodable {
            let createSummaryInChat: SummeryInChat
        }

        let request = GraphQLRequest<CreateSummaryInChatResponse>(
            document: mutation,
            variables: ["chatId": chatId],
            responseType: CreateSummaryInChatResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                applyIncomingSummary(response.createSummaryInChat)
            case .failure(let error):
                isFetchingChatSummaries = false
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in fetchSummaryInChat: \(error.localizedDescription)")
                throw error
            }
        } catch {
            isFetchingChatSummaries = false
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchSummaryInChat: \(error.localizedDescription)")
            throw error
        }
    }

    func applyIncomingSummary(_ summary: SummeryInChat) {
        if let index = allSummaries.firstIndex(where: { $0.id == summary.id }) {
            allSummaries[index] = summary
        } else {
            allSummaries.insert(summary, at: 0)
        }

        if let selected = selectedSummary, selected.id == summary.id {
            selectedSummary = summary
        }

        updateFetchingState(for: summary.status)

        if summary.status == .failed {
            showSummaryPopupUnavailable = true
        }

        embeddedSummarySyncHandler?.syncEmbeddedSummary(from: summary)
    }

    func updateFetchingState(for status: SummeryInChatStatus?) {
        switch status {
        case .pending:
            isFetchingChatSummaries = true
        case .completed, .failed, .none:
            isFetchingChatSummaries = false
        }
    }

    func fetchSummariesForUser(userId: String, modelContext: ModelContext, networkMonitor: NetworkMonitor, limit: Int? = nil) async {
        isLoading = true
        defer { isLoading = false }
        let localCache = SummaryLocalCache(modelContext: modelContext)
        if let localSummaries = try? await localCache.fetchSummaries(forUserId: userId),
           !localSummaries.isEmpty {
            allSummaries = localSummaries
        } else {
            allSummaries = []
        }
        guard networkMonitor.isConnected else { return }

        do {
            let result = try await Amplify.API.query(
                request: .list(
                    SummeryInChat.self,
                    limit: limit
                )
            )

            switch result {
            case .success(let paginatedList):
                let summaries = paginatedList.elements
                    .filter { $0.patientId == userId }
                    .sorted { lhs, rhs in
                        let lhsDate = lhs.createdAt?.foundationDate ?? .distantPast
                        let rhsDate = rhs.createdAt?.foundationDate ?? .distantPast
                        return rhsDate < lhsDate
                    }

                allSummaries = summaries
                Task {
                    try? await localCache.saveSummaries(summaries)
                }
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to fetch summaries for user \(userId): \(error.localizedDescription)")
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchSummariesForUser: \(error.localizedDescription)")
        }
    }

    func fetchSummaryById(_ id: String) async throws -> SummeryInChat? {
        isLoading = true
        defer { isLoading = false }

        let request = GraphQLRequest<GetSummeryInChatResponse>(
            document: SummeryInChatGraphQL.getByIdDocument,
            variables: ["id": id],
            responseType: GetSummeryInChatResponse.self
        )

        let result = try await Amplify.API.query(request: request)
        switch result {
        case .success(let response):
            return response.getSummeryInChat
        case .failure(let error):
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to fetch summary by id \(id): \(error.localizedDescription)")
            return nil
        }
    }
}
