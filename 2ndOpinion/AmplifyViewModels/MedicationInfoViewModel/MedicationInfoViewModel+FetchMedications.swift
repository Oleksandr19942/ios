//
//  MedicationInfoViewModel+FetchMedications.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import Foundation
import Amplify

@MainActor
extension MedicationInfoViewModel {
    func fetchMedications(userId: String, query: String? = nil, limit: Int = 20) async {
        isLoading = true
        errorMessage = nil

        let graphQLRequest = GraphQLRequest<SearchMedicationResponse>(
            document: """
            query SearchMedication($userId: String!, $query: String, $limit: Int) {
                searchMedication(userId: $userId, query: $query, limit: $limit) {
                    id
                    userId
                    name
                    strength
                    unit
                    form
                    frequency
                    url
                    medicalRecord
                    createdAt
                    updatedAt
                }
            }
            """,
            variables: [
                "userId": userId,
                "query": query,
                "limit": limit
            ],
            responseType: SearchMedicationResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: graphQLRequest)
            switch result {
            case .success(let response):
                self.medicationInfoList = response.searchMedication.sorted {
                    guard let date0 = $0.createdAt?.foundationDate,
                          let date1 = $1.createdAt?.foundationDate else {
                        return false
                    }
                    return date0 > date1
                }
                print("✅ searchMedication returned \(response.searchMedication.count) items")
            case .failure(let error):
                print("❌ GraphQL error: \(error)")
                self.errorMessage = "GraphQL error: \(error.errorDescription)"
            }
        } catch {
            print("❌ Unexpected error: \(error)")
            self.errorMessage = "Unexpected error: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
