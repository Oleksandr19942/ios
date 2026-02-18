//
//  DefaultUserRepository.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 18.02.2025.
//

import SwiftData
import SwiftUI
import Amplify
import FirebaseCrashlytics

@MainActor
final class DefaultUserRepository: UserRepository {
    private let networkService: UserNetworkService
    private let localCache: UserLocalCache

    init(networkService: UserNetworkService, localCache: UserLocalCache) {
        self.networkService = networkService
        self.localCache = localCache
    }
    
    func fetchUsers() async throws -> [UserDataModel] {
        do {
            let users = try await networkService.fetchUsers()
            let userDataModels = users.map { UserDataModel(user: $0) }
            try await localCache.saveUsers(userDataModels)
            return userDataModels
        } catch {
            Crashlytics.crashlytics().log("fetchUsers network failed, using local cache: \(error.localizedDescription)")
            return try await localCache.fetchUsers()
        }
    }
    
    func fetchUserByID(_ userID: String) async throws -> UserDataModel? {
        do {
            if let user = try await networkService.fetchUserByID(userID) {
                let userDataModel = UserDataModel(user: user)
                try await localCache.saveUser(userDataModel)
                return userDataModel
            } else {
                return nil
            }
        } catch {
            Crashlytics.crashlytics().log("fetchUserByID network failed for user \(userID): \(error.localizedDescription)")
        }

        if let cachedUser = try await localCache.fetchUserByID(userID) {
            return cachedUser
        }
        return nil
    }
    
    func updateUser(_ user: UserDataModel) async throws -> UserDataModel {
        do {
            let updateResult = try await Amplify.API.mutate(request: .update(user.toAmplifyUser()))
            
            if case .failure(let error) = updateResult {
                throw error
            }
            
            guard let fetchedUser = try await networkService.fetchUserByID(user.id) else {
                throw NSError(domain: "User not found after update", code: 404)
            }
            
            let updatedUser = user
            updatedUser.update(from: fetchedUser)
            try await localCache.saveUser(updatedUser)
            return updatedUser
        } catch {
            Crashlytics.crashlytics().log("updateUser failed for user \(user.id): \(error.localizedDescription)")
            throw error
        }
    }
    
    func fetchActiveAccount() async throws -> UserDataModel? {
        if let activeUserID = UserDefaults.standard.string(forKey: "activeUserID") {
            return try await fetchUserByID(activeUserID)
        }
        return nil
    }
    
    func saveActiveAccount(userID: String) throws {
        UserDefaults.standard.set(userID, forKey: "activeUserID")
    }
}
