//
//  SyncLocationViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.10.2025.
//

import Foundation
import Amplify

@MainActor
final class SyncLocationViewModel: ObservableObject {
    @Published var isUpdating = false
    @Published var updateSuccess = false
    @Published var errorMessage: String?

    private let userViewModel: UserViewModel
    private let maxWaitTime: UInt64 = 7_000_000_000

    init(userViewModel: UserViewModel) {
        self.userViewModel = userViewModel
    }

    @MainActor
    func updateUserLocation(
        city: String?,
        country: String? = nil,
        zip: String? = nil,
        latitude: Double?,
        longitude: Double?
    ) async {
        guard let latitude = latitude, let longitude = longitude else {
            print("❌ Missing coordinates")
            return
        }

        isUpdating = true
        defer { isUpdating = false }

        guard let userDataModel = userViewModel.user else {
            print("❌ User not found")
            return
        }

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
        } catch {
            print("❌ Failed to update user location:", error)
            errorMessage = error.localizedDescription
        }
    }
}
