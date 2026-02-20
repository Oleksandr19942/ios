//
//  SummeryViewModel+Update.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify
import Foundation
import FirebaseCrashlytics
import SwiftData

@MainActor
extension SummeryViewModel {
    func updateSummaryInChat(
        summary: SummeryInChat,
        modelContext: ModelContext? = nil
    ) async throws -> SummeryInChat {
        isUpdateSummary = true

        let mutation = """
        mutation UpdateSummaryInChat($newSummary: String!) {
          updateSummaryInChat(newSummary: $newSummary) {
            id
            chatId
            from
            to
            title
            patientId
            patientName
            patientAge
            patientGender
            date
            incomplete
            chiefComplaint
            historyOfPresentIllness
            locations
            sensaion
            timePattern
            saverity
            aggravatingFactors
            relievingFactors
            associatedSymptoms
            pastMedicalHistory
            medications
            allergies
            socialHistory
            familyHistory
            reviewOfSystems
            additionalComments
            vitals
            bloodPressure
            heartRate
            raspiratoryRate
            bodyTemperature
            oxygenSaturation
            weight
            labs
            imaging
            otherObjectiveData
            summaryOfKeyFindings
            primaryDiagnosis
            differentialDiagnoses
            referrals
            nonPharmacologicInterventions
            education
            safety
            createdAt
            owner
            updatedAt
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
                let refreshedSummary = try? await fetchSummeryById(updatedSummary.id)
                let finalSummary = refreshedSummary ?? updatedSummary
                if let index = allSummaries.firstIndex(where: { $0.id == finalSummary.id }) {
                    allSummaries[index] = finalSummary
                } else {
                    allSummaries.insert(finalSummary, at: 0)
                }
                if let modelContext {
                    let localCache = SummaryLocalCache(modelContext: modelContext)
                    try? await localCache.upsertSummary(finalSummary)
                }

                return finalSummary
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

private extension SummeryViewModel {
    func makeUpdateInput(from summary: SummeryInChat) -> [String: Any] {
        func stringOrNull(_ value: String?) -> Any {
            value ?? NSNull()
        }

        return [
            "id": summary.id,
            "chatId": summary.chatId,
            "patientId": stringOrNull(summary.patientId),
            "chiefComplaint": stringOrNull(summary.chiefComplaint),
            "locations": stringOrNull(summary.locations),
            "sensaion": stringOrNull(summary.sensaion),
            "timePattern": stringOrNull(summary.timePattern),
            "saverity": stringOrNull(summary.saverity),
            "aggravatingFactors": stringOrNull(summary.aggravatingFactors),
            "relievingFactors": stringOrNull(summary.relievingFactors),
            "associatedSymptoms": stringOrNull(summary.associatedSymptoms),
            "additionalComments": summary.additionalComments?.compactMap { $0 } ?? [],
            "bloodPressure": stringOrNull(summary.bloodPressure),
            "heartRate": stringOrNull(summary.heartRate),
            "raspiratoryRate": stringOrNull(summary.raspiratoryRate),
            "bodyTemperature": stringOrNull(summary.bodyTemperature),
            "oxygenSaturation": stringOrNull(summary.oxygenSaturation),
            "weight": stringOrNull(summary.weight)
        ]
    }
}
