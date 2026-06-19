//
//  SummaryViewModel+Update.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify
import Foundation
import FirebaseCrashlytics
import SwiftData

@MainActor
extension SummaryViewModel {
    func updateSummaryInChat(
        summary: SummeryInChat,
        modelContext: ModelContext? = nil
    ) async throws -> SummeryInChat {
        isUpdateSummary = true

        let mutation = """
        mutation UpdateSummaryInChat($newSummary: String!) {
          updateSummaryInChat(newSummary: $newSummary) {
            \(SummeryInChatGraphQL.selectionSet)
          }
        }
        """
        struct UpdateSummaryInChatResponse: Decodable {
            let updateSummaryInChat: SummeryInChat
        }
        
        let input = makeUpdateInput(from: summary)
        let newSummary: String
        do {
            let data = try JSONSerialization.data(withJSONObject: input, options: [])
            newSummary = String(data: data, encoding: .utf8) ?? "{}"
        } catch {
            throw error
        }
        let request = GraphQLRequest<UpdateSummaryInChatResponse>(
            document: mutation,
            variables: ["newSummary": newSummary],
            responseType: UpdateSummaryInChatResponse.self
        )
        
        do {
            let result = try await api.mutate(request: request)
            switch result {
            case .success(let response):
                let updatedSummary = response.updateSummaryInChat
                if let index = allSummaries.firstIndex(where: { $0.id == updatedSummary.id }) {
                    allSummaries[index] = updatedSummary
                } else {
                    allSummaries.insert(updatedSummary, at: 0)
                }
                if selectedSummary?.id == updatedSummary.id {
                    selectedSummary = updatedSummary
                }
                if let modelContext {
                    let localCache = SummaryLocalCache(modelContext: modelContext)
                    try? await localCache.upsertSummary(updatedSummary)
                }

                return updatedSummary
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in updateSummaryInChat: \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in updateSummaryInChat: \(error.localizedDescription)")
            throw error
        }
    }
}

private extension SummaryViewModel {
    func keysToDisplayString(_ raw: String?) -> String? {
        guard let raw = raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let parts = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let display = parts.map { part in
            (part.count == 10 && part.filter { $0 == "-" }.count == 2) ? part : part.localized
        }.joined(separator: ", ")
        return display.isEmpty ? nil : display
    }

    func makeUpdateInput(from summary: SummeryInChat) -> [String: Any] {
        func stringOrNull(_ value: String?) -> Any {
            value ?? NSNull()
        }

        return [
            "id": summary.id,
            "chatId": summary.chatId,
            "patientId": stringOrNull(summary.patientId),
            "chiefComplaint": stringOrNull(summary.chiefComplaint),
            "confidence": summary.confidence?.rawValue ?? NSNull(),
            "conditions": encodeConditions(summary.conditions)
        ]
    }

    func encodeConditions(_ conditions: [customConditionType?]?) -> [[String: Any]] {
        func stringOrNull(_ value: String?) -> Any {
            value ?? NSNull()
        }

        guard let conditions else { return [] }
        return conditions.compactMap { $0 }.map { condition in
            [
                "name": stringOrNull(condition.name),
                "probability": condition.probability ?? NSNull(),
                "careTier": stringOrNull(condition.careTier),
                "overview": stringOrNull(condition.overview),
                "symptoms": stringOrNull(condition.symptoms),
                "diagnosis": stringOrNull(condition.diagnosis),
                "treatment": stringOrNull(condition.treatment),
                "prognosis": stringOrNull(condition.prognosis)
            ]
        }
    }
}
