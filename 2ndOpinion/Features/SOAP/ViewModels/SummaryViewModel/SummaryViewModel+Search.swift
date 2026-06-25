//
//  SummaryViewModel+Search.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.08.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension SummaryViewModel {
    func searchSummaryInChat(userId: String, query: String? = nil, limit: Int? = nil) async {
        isLoading = true
        defer { isLoading = false }

        let document = """
        query SearchSummaryInChat(
            $userId: String!,
            $query: String,
            $limit: Int
        ) {
            searchSummaryInChat(
                userId: $userId,
                query: $query,
                limit: $limit
            ) {
                \(SummeryInChatGraphQL.selectionSet)
            }
        }
        """

        var variables: [String: Any] = ["userId": userId]

        if let query = query {
            variables["query"] = query
        }
        if let limit = limit {
            variables["limit"] = limit
        }

        let request = GraphQLRequest<SearchSummaryInChatResponse>(
            document: document,
            variables: variables,
            responseType: SearchSummaryInChatResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                DispatchQueue.main.async {
                    self.allSummaries = (response.searchSummaryInChat ?? []).sorted { lhs, rhs in
                        let lhsDate = lhs.createdAt?.foundationDate ?? Date.distantPast
                        let rhsDate = rhs.createdAt?.foundationDate ?? Date.distantPast
                        return rhsDate < lhsDate
                    }
                }
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL Error in searchSummaryInChat: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.allSummaries = []
                }
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in searchSummaryInChat: \(error.localizedDescription)")
            DispatchQueue.main.async {
                self.allSummaries = []
            }
        }
    }
}
