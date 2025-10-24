//
//  DefaultUserRepository.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 18.02.2025.
//

import SwiftData
import SwiftUI
import Amplify

final class DefaultUserRepository: UserRepository {
    private let networkService: UserNetworkService
    private let localCache: UserLocalCache
    private let modelContext: ModelContext
    
    init(networkService: UserNetworkService, localCache: UserLocalCache, modelContext: ModelContext) {
        self.networkService = networkService
        self.localCache = localCache
        self.modelContext = modelContext
    }
    
    func fetchUsers() async throws -> [UserDataModel] {
        do {
            let users = try await networkService.fetchUsers()
            let userDataModels = users.map { UserDataModel(user: $0) }
            try await localCache.saveUsers(userDataModels)
            return userDataModels
        } catch {
            return try await localCache.fetchUsers()
        }
    }
    
    func fetchUserByID(_ userID: String) async throws -> UserDataModel? {
        do {
            if let user = try await networkService.fetchUserByID(userID) {
                let userDataModel = UserDataModel(user: user)
                try await localCache.saveUser(userDataModel)
                print("✅ Fetched user from network and updated cache: \(userDataModel.id)")
                return userDataModel
            } else {
                print("⚠️ User not found on backend: \(userID)")
                return nil
            }
        } catch {
            print("⚠️ Network fetch failed for user \(userID): \(error.localizedDescription)")
        }

        if let cachedUser = try await localCache.fetchUserByID(userID) {
            print("ℹ️ Network unavailable, returning cached user: \(cachedUser.id)")
            return cachedUser
        }

        print("⚠️ User not found anywhere: \(userID)")
        return nil
    }
    
    func updateUser(_ user: UserDataModel) async throws -> UserDataModel {
        do {
            print("Updating user on the server: \(user.id)")
            
            let updateResult = try await Amplify.API.mutate(request: .update(user.toAmplifyUser()))
            
            if case .failure(let error) = updateResult {
                print("Failed to update user on the server: \(error)")
                throw error
            }
            
            print("User updated successfully on the server: \(user.id)")
            
            guard let fetchedUser = try await networkService.fetchUserByID(user.id) else {
                throw NSError(domain: "User not found after update", code: 404)
            }
            
            let updatedUser = user
            updatedUser.update(from: fetchedUser)
            try await localCache.saveUser(updatedUser)
            
            print("User updated in cache: \(user.id)")
            
            return updatedUser
        } catch {
            print("Error updating user: \(error.localizedDescription)")
            throw error
        }
    }
    
    func saveUser(_ user: UserDataModel) async throws {
        try await localCache.saveUser(user)
        try await networkService.updateUser(user.toAmplifyUser())
        
        modelContext.insert(user)
        try modelContext.save()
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
