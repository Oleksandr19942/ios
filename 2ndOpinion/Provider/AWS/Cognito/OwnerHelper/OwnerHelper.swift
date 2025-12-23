//
//  OwnerHelper.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 23.12.2025.
//

import Amplify

@MainActor
func getOwnerId() async -> String? {
    do {
        let user = try await Amplify.Auth.getCurrentUser()
        return user.userId
    } catch {
        print("Failed to get current user: \(error)")
        return nil
    }
}
