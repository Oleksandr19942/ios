//
//  SummeryViewModel+Fetch.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.08.2025.
//

import Foundation
import Amplify

@MainActor
extension SummeryViewModel {
    func fetchSummeryInChat(chatId: String, messagesId: [String]? = nil, from: Date? = nil, to: Date? = nil) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let mutation = """
        mutation createSummaryInChat($chatId: String!, $messagesId: [String], $from: AWSDateTime, $to: AWSDateTime) {
          createSummaryInChat(chatId: $chatId, messagesId: $messagesId, from: $from, to: $to) {
            id
            chatId
            from
            to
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
                print("✅ Created summary with id:", summary.id)
                allSummaries.insert(summary, at: 0)
            case .failure(let error):
                print("❌ GraphQL error:", error)
                throw error
            }
        } catch {
            print("⚠️ Unexpected error:", error)
            throw error
        }
    }
    
    func fetchAllSummaries(chatId: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let result = try await Amplify.API.query(request: .list(
                SummeryInChat.self,
                where: SummeryInChat.keys.chatId == chatId
            ))
            
            switch result {
            case .success(let summaries):
                DispatchQueue.main.async {
                    self.allSummaries = summaries.elements
                }
                print("✅ Fetched summaries count: \(summaries.elements.count)")
            case .failure(let error):
                print("❌ GraphQL query error:", error)
                throw error
            }
        } catch {
            print("⚠️ Unexpected error:", error)
            throw error
        }
    }
    
    func getSummaryById(summaryId: String) async throws -> customSummaryInChatType? {
        print("🔹 Fetching summary with id:", summaryId)
        
        let result = try await Amplify.API.query(request: .list(ChatMessage.self))
        
        switch result {
        case .success(let messages):
            print("✅ Fetched ChatMessages count:", messages.count)
            
            for message in messages {
                if let summary = message.summary {
                    print("   • ChatMessage id:", message.id, "has summary id:", summary.id)
                } else {
                    print("   • ChatMessage id:", message.id, "has no summary")
                }
            }
            
            let foundSummary = messages.first { $0.summary?.id == summaryId }?.summary
            if let summary = foundSummary {
                print("🎯 Found summary:", summary)
            } else {
                print("⚠️ Summary not found for id:", summaryId)
            }
            return foundSummary
            
        case .failure(let error):
            print("❌ Failed to fetch ChatMessages:", error)
            throw error
        }
    }
}
