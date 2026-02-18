//
//  UserNetworkManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftUI
import Amplify
import FirebaseCrashlytics

final class UserNetworkManager: UserNetworkService {
    func fetchUsers() async throws -> [User] {
        do {
            let result = try await Amplify.API.query(request: .list(User.self))
            switch result {
            case .success(let users):
                return users.elements
            case .failure(let error):
                Crashlytics.crashlytics().log("UserNetworkManager.fetchUsers failure: \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().log("UserNetworkManager.fetchUsers error: \(error.localizedDescription)")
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
                Crashlytics.crashlytics().log("UserNetworkManager.fetchUserByID failure for \(userID): \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().log("UserNetworkManager.fetchUserByID error for \(userID): \(error.localizedDescription)")
            throw error
        }
    }

    func updateUser(_ user: User) async throws {
        do {
            let result = try await Amplify.API.mutate(request: .update(user))
            if case .failure(let error) = result {
                Crashlytics.crashlytics().log("UserNetworkManager.updateUser failure for \(user.id): \(error.localizedDescription)")
                throw error
            }
        } catch {
            Crashlytics.crashlytics().log("UserNetworkManager.updateUser error for \(user.id): \(error.localizedDescription)")
            throw error
        }
    }
}
