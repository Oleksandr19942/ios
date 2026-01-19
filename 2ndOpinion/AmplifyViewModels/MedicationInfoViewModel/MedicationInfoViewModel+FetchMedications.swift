//
//  MedicationInfoViewModel+FetchMedications.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.07.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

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
                self.errorMessage = "GraphQL error: \(error.errorDescription)"
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("GraphQL error in fetchMedications: \(error.errorDescription)")
            }
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error in fetchMedications: \(error.localizedDescription)")
            self.errorMessage = "Unexpected error: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
