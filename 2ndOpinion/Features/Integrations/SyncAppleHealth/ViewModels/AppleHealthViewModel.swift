//
//  AppleHealthViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.12.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
final class AppleHealthViewModel: ObservableObject {
    @Published var isSaving = false
    @Published var saveSuccess = false
    @Published var errorMessage: String?

    let healthManager: HealthKitService
    let userViewModel: UserViewModel

    init(
        healthManager: HealthKitService = .shared,
        userViewModel: UserViewModel
    ) {
        self.healthManager = healthManager
        self.userViewModel = userViewModel
    }

    // MARK: - Backend upload

    /// Builds the payload from current in-memory HealthKit data and uploads it to the backend.
    /// Called by `HealthKitSyncCoordinator` after a successful `readAllHealthData`.
    @discardableResult
    func saveAppleHealth(isConnected: Bool? = nil) async -> Bool {
        guard let userId = userViewModel.user?.id else { return false }

        let isConnectedValue = isConnected ?? healthManager.isHealthKitActive
        isSaving = true
        defer { isSaving = false }

        do {
            let payload = buildPayload()
            guard let jsonString = try AppleHealthPayloadSerializer.jsonString(from: payload) else {
                return false
            }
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
            saveSuccess = true
            return true

        } catch {
            errorMessage = error.localizedDescription
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to save Apple Health: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Legacy entry point (kept for test compatibility)

    /// Reads HealthKit data if not yet fetched this session and uploads to the backend.
    /// Prefer `HealthKitSyncCoordinator.sync(mode:)` for new call sites.
    func syncHealthKitDataFromDevice(isConnected: Bool? = nil) async {
        guard let user = userViewModel.user else { return }
        guard user.accountType == .main else { return }
        guard healthManager.canFetchHealthData() else {
            errorMessage = "HealthKit access is not available or not authorized"
            return
        }
        if !healthManager.isDataFetched {
            await healthManager.readAllHealthData()
        }
        _ = await saveAppleHealth(isConnected: isConnected)
    }
}
