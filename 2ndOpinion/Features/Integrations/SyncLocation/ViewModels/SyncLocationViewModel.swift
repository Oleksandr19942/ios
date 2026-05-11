//
//  SyncLocationViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.10.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

@MainActor
final class SyncLocationViewModel: ObservableObject {
    @Published var isUpdating = false
    @Published var updateSuccess = false
    @Published var errorMessage: String?

    private let userViewModel: UserViewModel

    init(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
    }

    @discardableResult
    func updateUserLocation(
        city: String?,
        country: String? = nil,
        zip: String? = nil,
        latitude: Double?,
        longitude: Double?
    ) async -> Bool {
        guard let latitude = latitude, let longitude = longitude else {
            Crashlytics.crashlytics().log("updateUserLocation failed: missing coordinates")
            updateSuccess = false
            return false
        }

        isUpdating = true
        defer { isUpdating = false }

        guard let userDataModel = userViewModel.user else {
            Crashlytics.crashlytics().log("updateUserLocation failed: user not found")
            updateSuccess = false
            return false
        }

        updateSuccess = false
        errorMessage = nil

        do {
            var amplifyUser = userDataModel.toAmplifyUser()
            amplifyUser.location = Location(
                country: country,
                city: city,
                zip: zip,
                latitude: latitude,
                longitude: longitude
            )

            _ = try await Amplify.API.mutate(request: .update(amplifyUser))

            updateSuccess = true
            print("""
               ✅ User location updated successfully.
               ┌──────────────────────────────
               │ ID: \(userDataModel.id)
               │ City: \(city ?? "-")
               │ Country: \(country ?? "-")
               │ ZIP: \(zip ?? "-")
               │ Latitude: \(latitude)
               │ Longitude: \(longitude)
               └──────────────────────────────
               """)
            return true
        } catch {
            print("❌ Failed to update user location:", error)
            errorMessage = error.localizedDescription
            updateSuccess = false
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update user location: \(error.localizedDescription)")
            return false
        }
    }
}
