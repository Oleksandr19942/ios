//
//  UserNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI
import Amplify

final class UserNetworkManager: UserNetworkService {
    func fetchUsers() async throws -> [User] {
        do {
            print("🔍 Fetching users from Amplify...")

            let result = try await Amplify.API.query(request: .list(User.self))

            switch result {
            case .success(let users):
                print("✅ Successfully fetched \(users.elements.count) users.")
                return users.elements
            case .failure(let error):
                print("❌ Failed to fetch users: \(error.localizedDescription)")
                throw error
            }
        } catch {
            print("⚠️ Unexpected error while fetching users: \(error.localizedDescription)")
            throw error
        }
    }

    func fetchUserByID(_ userID: String) async throws -> User? {
        do {
            let request = GraphQLRequest<User>.get(User.self, byId: userID)
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let user):
                return user
            case .failure(let error):
                throw error
            }
        } catch {
            throw error
        }
    }

    func updateUser(_ user: User) async throws {
        do {
            let result = try await Amplify.API.mutate(request: .update(user))
            if case .failure(let error) = result {
                throw error
            }
        } catch {
            throw error
        }
    }
}
