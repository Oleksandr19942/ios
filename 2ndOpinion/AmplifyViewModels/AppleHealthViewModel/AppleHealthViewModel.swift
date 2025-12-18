//
//  AppleHealthViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//


import Foundation
import Amplify

private enum AppleHealthPolicy {
    static let lastSavedDateKey = "appleHealth.lastSavedDate"
}


@MainActor
final class AppleHealthViewModel: ObservableObject {
    @Published var isSaving = false
    @Published var saveSuccess = false
    @Published var errorMessage: String?
    
    let healthManager: HealthKitManager
    let userViewModel: UserViewModel
    
    init(
        healthManager: HealthKitManager = .shared,
        userViewModel: UserViewModel
    ) {
        self.healthManager = healthManager
        self.userViewModel = userViewModel
    }
    
    func saveAppleHealth(
        isConnected: Bool? = nil
    ) async {
        guard let userId = userViewModel.user?.id else {
            print("❌ User ID missing, cannot save Apple Health")
            return
        }

        let isConnectedValue = isConnected ?? healthManager.isHealthKitActive

        isSaving = true
        defer { isSaving = false }

        do {
            let payload = buildPayload()
            let jsonData = try JSONEncoder.appleHealth.encode(payload)
            let jsonString = String(data: jsonData, encoding: .utf8)

            let appleHealth = AppleHealth(
                id: UUID().uuidString,
                userId: userId,
                isConnected: isConnectedValue,
                data: jsonString
            )

            _ = try await Amplify.API.mutate(
                request: .create(appleHealth)
            )

            saveSuccess = true
            print("✅ Apple Health data saved")

        } catch {
            errorMessage = error.localizedDescription
            print("❌ Failed to save Apple Health:", error)
        }
    }

    func saveAppleHealthOncePerDay(
        isConnected: Bool? = nil
    ) async {
        guard let user = userViewModel.user else { return }
        guard user.accountType == .main else { return }

        let isConnectedValue = isConnected ?? healthManager.isHealthKitActive
        let defaults = UserDefaults.standard
        let now = Date()

        if let lastSaved = defaults.object(forKey: AppleHealthPolicy.lastSavedDateKey) as? Date,
           Calendar.current.isDate(lastSaved, inSameDayAs: now) {
            return
        }

        await saveAppleHealth(isConnected: isConnectedValue)

        if saveSuccess {
            defaults.set(now, forKey: AppleHealthPolicy.lastSavedDateKey)
        }
    }
}
