//
//  MedicationInfoViewModel+CRUD.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.07.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
extension MedicationInfoViewModel {
    func createMedicationForUser(_ userID: String) async {
        isLoading = true
        errorMessage = nil
        
        guard let ownerId = await getOwnerId() else {
            errorMessage = "No logged in user"
            isLoading = false
            return
        }

        let newMedication = Medication(
            userId: userID,
            url: imageURL,
            name: name,
            strength: strength,
            unit: unit,
            form: form,
            duration: duration,
            frequency: frequency,
            owner: ownerId,
            updatedAt: Temporal.DateTime(startDate)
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
            duration: duration,
            frequency: frequency,
            updatedAt: Temporal.DateTime(startDate)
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
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("Failed to create medication: \(apiError.errorDescription)")
                errorMessage = "API Error: \(apiError.errorDescription)"
            }
        } catch {
            errorMessage = "Unexpected error: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error during createMedication: \(error.localizedDescription)")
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
                Crashlytics.crashlytics().record(error: apiError)
                Crashlytics.crashlytics().log("Failed to update medication: \(apiError.errorDescription)")
                errorMessage = "API Error: \(apiError.errorDescription)"
            }

        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error during updateMedication: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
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
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to delete medication: \(error.errorDescription)")
            }
        } catch {
            print("❌ Unexpected error: \(error.localizedDescription)")
            errorMessage = "Unexpected error: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Unexpected error during deleteMedication: \(error.localizedDescription)")
        }

        isLoading = false
    }
}
