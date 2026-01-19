//
//  SummeryViewModel+Delete.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 15.01.2026.
//

import Foundation
import Amplify

@MainActor
extension SummeryViewModel {
    func deleteSummary(summaryId: String) async throws {
           isLoading = true
           defer { isLoading = false }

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
                   print("🗑️ Summary deleted:", summaryId)

               case .failure(let error):
                   print("❌ Failed to delete summary:", error)
                   throw error
               }
           } catch {
               print("⚠️ Unexpected delete error:", error)
               throw error
           }
       }
}
