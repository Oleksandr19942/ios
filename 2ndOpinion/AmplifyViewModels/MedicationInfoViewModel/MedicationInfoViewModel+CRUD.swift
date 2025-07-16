//
//  MedicationInfoViewModel+CRUD.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.07.2025.
//

import Foundation
import Amplify

@MainActor
extension MedicationInfoViewModel {
    func createMedicationForUser(_ userID: String) async {
        isLoading = true
        errorMessage = nil

        let newMedication = Medication(
            userId: userID,
            url: imageURL,
            name: name,
            strength: strength,
            unit: unit,
            form: form,
            frequency: frequency
        )

        await createMedication(newMedication: newMedication)
        isLoading = false
    }

    func updateMedicationForUser(_ userID: String) async {
        guard let existingID = medicationInfo?.id else {
            errorMessage = "Missing medication ID for update"
            return
        }

        isLoading = true
        errorMessage = nil

        let updatedMedication = Medication(
            id: existingID,
            userId: userID,
            url: imageURL,
            name: name,
            strength: strength,
            unit: unit,
            form: form,
            frequency: frequency
        )

        await updateMedication(updatedMedication)
        isLoading = false
    }
    
    func createMedication(newMedication: Medication) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await Amplify.API.mutate(request: .create(newMedication))
            switch result {
            case .success(let createdMedication):
                medicationInfoList.append(createdMedication)
                medicationInfo = createdMedication
            case .failure(let apiError):
                print("❌ Failed to create medication: \(apiError)")
                errorMessage = "API Error: \(apiError.errorDescription)"
            }
        } catch {
            print("❌ Unexpected error during createMedication: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    func updateMedication(_ updatedMedication: Medication) async {
        isLoading = true
        errorMessage = nil
        print("🔄 Trying to update medication with id: \(updatedMedication.id)")
        do {
            let result = try await Amplify.API.mutate(request: .update(updatedMedication))

            switch result {
            case .success(let medication):
                print("✅ Medication updated with id: \(medication.id)")
                if let index = medicationInfoList.firstIndex(where: { $0.id == medication.id }) {
                    medicationInfoList[index] = medication
                }
                medicationInfo = medication

            case .failure(let apiError):
                print("❌ Failed to update medication: \(apiError)")
                errorMessage = "API Error: \(apiError.errorDescription)"
            }

        } catch {
            print("❌ Unexpected error during updateMedication: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
        }

        isLoading = false
    }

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
    
    func deleteMedication(_ medication: Medication) async {
        isLoading = true
        errorMessage = nil

        do {
            let result = try await Amplify.API.mutate(request: .delete(medication))
            switch result {
            case .success(let deletedMedication):
                print("✅ Medication deleted successfully: \(deletedMedication)")
                medicationInfoList.removeAll { $0.id == deletedMedication.id }
                if medicationInfo?.id == deletedMedication.id {
                    medicationInfo = nil
                }

            case .failure(let error):
                print("❌ Failed to delete medication: \(error)")
                errorMessage = "Failed to delete medication: \(error.errorDescription)"
            }
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
