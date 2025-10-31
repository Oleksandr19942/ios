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

    func updateUserLocation(city: String?, country: String? = nil, zip: String? = nil, latitude: Double?, longitude: Double?
    ) async {
        guard let latitude = latitude, let longitude = longitude else {
            print("❌ Missing coordinates")
            return
        }

        isUpdating = true
        defer { isUpdating = false }

        var user: User?
        var waitedSeconds = 0
        while user == nil && waitedSeconds < 7 {
            user = userViewModel.activeAccount
            if user == nil {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                waitedSeconds += 1
                print("⏳ Waiting for user... \(waitedSeconds)s")
            }
        }

        guard let user else {
            print("❌ User not found after 7 seconds")
            return
        }

        do {
            var updatedUser = user
            let newLocation = Location(
                country: country,
                city: city,
                zip: zip,
                latitude: latitude,
                longitude: longitude
            )
            updatedUser.location = newLocation
            _ = try await Amplify.API.mutate(request: .update(updatedUser))

            updateSuccess = true
            print("""
               ✅ User location updated successfully.
               ┌──────────────────────────────
               │ ID: \(user.id)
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
