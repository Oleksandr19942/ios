//
//  MedicationInfoViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.07.2025.
//

import Foundation
import Amplify

@MainActor
class MedicationInfoViewModel: ObservableObject {
    @Published var medicationInfo: MedicationInfoType?
    @Published var medicationInfoList: [MedicationInfoType] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var nextToken: String? = nil

    func fetchMedicationInfo(from url: String) async {
        isLoading = true
        errorMessage = nil
        medicationInfo = nil

        let document = """
        mutation GetMedicationInfo($url: String!) {
            getMedicationInfo(url: $url) {
                name
                strength
                unit
                form
                frequency
            }
        }
        """

        let request = GraphQLRequest<MedicationInfoResponse>(
            document: document,
            variables: ["url": url],
            responseType: MedicationInfoResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)

            switch result {
            case .success(let response):
                let data = response.getMedicationInfo
                self.medicationInfo = data
                print("✅ Medication Info: \(data)")
            case .failure(let error):
                self.errorMessage = "❌ API error: \(error.errorDescription)"
                print("❌ GraphQL error: \(error)")
            }
        } catch {
            self.errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }

        isLoading = false
    }
    
    func fetchMedications(userId: String, limit: Int = 20) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let result = try await Amplify.API.query(request: .get(User.self, byId: userId))
            switch result {
            case .success(let user):
                if let user = user {
                    let medications = user.medications?.compactMap { $0 } ?? []
                    self.medicationInfoList = medications
                    print("✅ Fetched medications: \(medications.count)")
                    self.nextToken = nil
                } else {
                    self.errorMessage = "❌ User not found"
                    print("❌ User not found")
                }
            case .failure(let error):
                self.errorMessage = "❌ API error: \(error.errorDescription)"
                print("❌ GraphQL error: \(error)")
            }
        } catch {
            self.errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }
        
        isLoading = false
    }
    
    func updateMedicationInUser(user: User, updatedMedication: MedicationInfoType, at index: Int) async {
        var updatedUser = user
        var meds = updatedUser.medications ?? []
        
        if meds.indices.contains(index) {
            meds[index] = updatedMedication
            updatedUser.medications = meds
        } else {
            print("❌ Index out of range")
            return
        }

        do {
            let result = try await Amplify.API.mutate(request: .update(updatedUser))
            switch result {
            case .success(let user):
                print("✅ Updated user with meds")
                self.medicationInfoList = user.medications?.compactMap { $0 } ?? []
            case .failure(let error):
                print("❌ Failed to update user: \(error)")
            }
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
        }
    }
    
    func deleteMedicationInfo(user: User, at index: Int) async {
        isLoading = true
        errorMessage = nil

        var updatedUser = user
        var meds = updatedUser.medications ?? []

        if meds.indices.contains(index) {
            meds.remove(at: index)
            updatedUser.medications = meds
        } else {
            print("❌ Index out of range")
            isLoading = false
            return
        }

        do {
            let result = try await Amplify.API.mutate(request: .update(updatedUser))

            switch result {
            case .success(let user):
                print("✅ Medication deleted from user profile")
                self.medicationInfoList = user.medications?.compactMap { $0 } ?? []
            case .failure(let error):
                self.errorMessage = "❌ API error: \(error.errorDescription)"
                print("❌ Delete error: \(error)")
            }
        } catch {
            self.errorMessage = "❌ Unexpected error: \(error.localizedDescription)"
            print("❌ Unexpected error: \(error)")
        }

        isLoading = false
    }
}
