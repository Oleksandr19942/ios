//
//  SummeryViewModel+Fetch.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.08.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics
import SwiftData

@MainActor
extension SummeryViewModel {
    func fetchSummeryInChat(chatId: String, messagesId: [String]? = nil, from: Date? = nil, to: Date? = nil) async throws {
        isFetchingChatSummaries = true
        
        let mutation = """
        mutation createSummaryInChat($chatId: String!, $messagesId: [String], $from: AWSDateTime, $to: AWSDateTime) {
          createSummaryInChat(chatId: $chatId, messagesId: $messagesId, from: $from, to: $to) {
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
            onset
            duration
            frequency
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
        
        var variables: [String: Any] = ["chatId": chatId]
        
        if let messagesId = messagesId {
            variables["messagesId"] = messagesId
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
                allSummaries.insert(summary, at: 0)
            case .failure(let error):
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in fetchSummeryInChat: \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchSummeryInChat: \(error.localizedDescription)")
            throw error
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
    
    func fetchSummeryById(_ id: String) async throws -> SummeryInChat? {
        isLoading = true
        defer { isLoading = false }
        let result = try await Amplify.API.query(request: .get(SummeryInChat.self, byId: id))
        switch result {
        case .success(let summary):
            return summary
        case .failure(let error):
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to fetch summary by id \(id): \(error.localizedDescription)")
            return nil
        }
    }
}
