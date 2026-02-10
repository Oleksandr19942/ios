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
            chiefComplaint
            historyOfPresentIllness
            pastMedicalHistory
            medications
            allergies
            socialHistory
            familyHistory
            reviewOfSystems
            additionalComments
            vitals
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
        func arrayOrNull(_ array: [String?]?) -> Any {
            guard let array else { return NSNull() }
            return array.compactMap { $0 }
        }
        
        func stringOrNull(_ value: String?) -> Any {
            value ?? NSNull()
        }
        
        func intOrNull(_ value: Int?) -> Any {
            value ?? NSNull()
        }
        
        func dateTimeOrNull(_ value: Temporal.DateTime?) -> Any {
            value?.iso8601String ?? NSNull()
        }
        
        return [
            "id": summary.id,
            "chatId": summary.chatId,
            "from": summary.from.iso8601String,
            "to": summary.to.iso8601String,
            "title": (summary.title?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
                ? summary.title!
                : "SOAP note",
            "patientId": stringOrNull(summary.patientId),
            "patientName": stringOrNull(summary.patientName),
            "patientAge": intOrNull(summary.patientAge),
            "patientGender": stringOrNull(summary.patientGender),
            "date": dateTimeOrNull(summary.date),
            "chiefComplaint": stringOrNull(summary.chiefComplaint),
            "historyOfPresentIllness": stringOrNull(summary.historyOfPresentIllness),
            "pastMedicalHistory": arrayOrNull(summary.pastMedicalHistory),
            "medications": arrayOrNull(summary.medications),
            "allergies": arrayOrNull(summary.allergies),
            "socialHistory": stringOrNull(summary.socialHistory),
            "familyHistory": stringOrNull(summary.familyHistory),
            "reviewOfSystems": stringOrNull(summary.reviewOfSystems),
            "additionalComments": arrayOrNull(summary.additionalComments),
            "vitals": stringOrNull(summary.vitals),
            "labs": stringOrNull(summary.labs),
            "imaging": stringOrNull(summary.imaging),
            "otherObjectiveData": stringOrNull(summary.otherObjectiveData),
            "summaryOfKeyFindings": arrayOrNull(summary.summaryOfKeyFindings),
            "primaryDiagnosis": stringOrNull(summary.primaryDiagnosis),
            "differentialDiagnoses": arrayOrNull(summary.differentialDiagnoses),
            "referrals": arrayOrNull(summary.referrals),
            "nonPharmacologicInterventions": arrayOrNull(summary.nonPharmacologicInterventions),
            "education": arrayOrNull(summary.education),
            "safety": arrayOrNull(summary.safety)
        ]
    }
}
