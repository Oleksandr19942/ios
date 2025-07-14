//
//  MedicationInfoViewModel+CRUD.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.07.2025.
//

import Foundation
import Amplify

extension MedicationInfoViewModel {
    @MainActor
    func saveMedication(for userID: String, editingIndex: Int?) async {
        let newMed = MedicationInfoType(
            url: self.imageURL,
            name: self.name,
            strength: self.strength,
            unit: self.unit,
            form: self.form,
            frequency: self.frequency
        )
        
        if let index = editingIndex {
            await updateMedicationInUser(userID: userID, updatedMedication: newMed, at: index)
        } else {
            await createMedication(for: userID, newMedication: newMed)
        }
    }
    
    func createMedication(for userID: String, newMedication: MedicationInfoType) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let request = GraphQLRequest<User>.get(User.self, byId: userID)
            let result = try await Amplify.API.query(request: request)
            
            switch result {
            case .success(let user):
                guard var existingUser = user else {
                    print("❌ User not found")
                    errorMessage = "User not found"
                    return
                }
                var meds = existingUser.medications ?? []
                meds.append(newMedication)
                existingUser.medications = meds
                let updateResult = try await Amplify.API.mutate(request: .update(existingUser))
                
                switch updateResult {
                case .success(let updatedUser):
                    print("✅ Medication created for user: \(updatedUser.id)")
                    self.medicationInfoList = updatedUser.medications?.compactMap { $0 } ?? []
                case .failure(let error):
                    print("❌ Failed to update user: \(error)")
                    errorMessage = "Failed to update user: \(error.errorDescription)"
                }
                
            case .failure(let error):
                print("❌ Failed to fetch user: \(error)")
                errorMessage = "API error: \(error.errorDescription)"
            }
            
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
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
    
    func updateMedicationInUser(userID: String, updatedMedication: MedicationInfoType, at index: Int) async {
        isLoading = true
        errorMessage = nil

        do {
            let request = GraphQLRequest<User>.get(User.self, byId: userID)
            let result = try await Amplify.API.query(request: request)

            switch result {
            case .success(let user):
                guard var existingUser = user else {
                    print("❌ User not found")
                    errorMessage = "User not found"
                    isLoading = false
                    return
                }

                var meds = existingUser.medications ?? []

                guard meds.indices.contains(index) else {
                    print("❌ Index out of range")
                    isLoading = false
                    return
                }

                meds[index] = updatedMedication
                existingUser.medications = meds

                let updateResult = try await Amplify.API.mutate(request: .update(existingUser))
                switch updateResult {
                case .success(let updatedUser):
                    print("✅ Updated user with meds")
                    self.medicationInfoList = updatedUser.medications?.compactMap { $0 } ?? []
                case .failure(let error):
                    print("❌ Failed to update user: \(error)")
                    errorMessage = "Failed to update user: \(error.errorDescription)"
                }

            case .failure(let error):
                print("❌ Failed to fetch user: \(error)")
                errorMessage = "API error: \(error.errorDescription)"
            }

        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
        }

        isLoading = false
    }
    
    func deleteMedicationInfo(userID: String, at index: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let request = GraphQLRequest<User>.get(User.self, byId: userID)
            let result = try await Amplify.API.query(request: request)
            
            switch result {
            case .success(let user):
                guard var existingUser = user else {
                    print("❌ User not found")
                    errorMessage = "User not found"
                    isLoading = false
                    return
                }
                
                var meds = existingUser.medications ?? []
                guard meds.indices.contains(index) else {
                    print("❌ Index out of range")
                    isLoading = false
                    return
                }
                
                meds.remove(at: index)
                existingUser.medications = meds
                
                
                let updateResult = try await Amplify.API.mutate(request: .update(existingUser))
                
                switch updateResult {
                case .success(let updatedUser):
                    print("✅ Medication deleted from user profile")
                    self.medicationInfoList = updatedUser.medications?.compactMap { $0 } ?? []
                case .failure(let error):
                    print("❌ Failed to update user after delete: \(error)")
                    errorMessage = "Failed to update user: \(error.errorDescription)"
                }
                
            case .failure(let error):
                print("❌ Failed to fetch user for delete: \(error)")
                errorMessage = "API error: \(error.errorDescription)"
            }
            
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
}
