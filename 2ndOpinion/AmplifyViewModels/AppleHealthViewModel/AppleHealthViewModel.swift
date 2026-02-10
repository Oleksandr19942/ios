//
//  AppleHealthViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//


import Foundation
import Amplify
import FirebaseCrashlytics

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
    ) async -> Bool {
        guard let userId = userViewModel.user?.id else { return false }

        let isConnectedValue = isConnected ?? healthManager.isHealthKitActive
        isSaving = true
        defer { isSaving = false }

        do {
            let payload = buildPayload()
            let jsonData = try JSONEncoder.appleHealth.encode(payload)
            let jsonString = String(data: jsonData, encoding: .utf8)
            
            guard let ownerId = await getOwnerId() else {
                errorMessage = "No logged in user"
                Crashlytics.crashlytics().log("saveAppleHealth failed: no ownerId")
                return false
            }

            let appleHealth = AppleHealth(
                id: UUID().uuidString,
                userId: userId,
                isConnected: isConnectedValue,
                data: jsonString,
                owner: ownerId
            )

            _ = try await Amplify.API.mutate(request: .create(appleHealth))
            return true

        } catch {
            errorMessage = error.localizedDescription
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save Apple Health: \(error.localizedDescription)")
            return false
        }
    }

    func saveAppleHealthOncePerDay(
        isConnected: Bool? = nil
    ) async {
        guard let user = userViewModel.user else { return }
        guard user.accountType == .main else { return }
        let defaults = UserDefaults.standard
        let now = Date()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)

        if let lastSaved = defaults.object(forKey: AppleHealthPolicy.lastSavedDateKey) as? Date {
            let lastSavedDay = calendar.startOfDay(for: lastSaved)
            if lastSavedDay == today {
                return
            }
        }

        if healthManager.canFetchHealthData() {
            if !healthManager.isDataFetched {
                await healthManager.readAllHealthData()
            }
        } else {
            errorMessage = "HealthKit access is not available or not authorized"
            return
        }

        let success = await saveAppleHealth(isConnected: isConnected)
        if success {
            defaults.set(today, forKey: AppleHealthPolicy.lastSavedDateKey)
        }
    }
}
