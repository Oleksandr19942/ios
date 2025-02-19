//
//  UserRepositoryProtocol.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 18.02.2025.
//

import SwiftData
import Foundation

// MARK: - User Repository Protocol
protocol UserRepository {
    func fetchUsers() async throws -> [UserDataModel]
    func fetchUserByID(_ userID: String) async throws -> UserDataModel?
    func saveUser(_ user: UserDataModel) async throws
    func updateUser(_ user: UserDataModel) async throws
    func fetchActiveAccount() async throws -> UserDataModel?
    func saveActiveAccount(userID: String) throws
}

// MARK: - Default User Repository Implementation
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
        if let cachedUser = try await localCache.fetchUserByID(userID) {
            return cachedUser
        }
        
        if let user = try await networkService.fetchUserByID(userID) {
            let userDataModel = UserDataModel(user: user)
            
            try await localCache.saveUser(userDataModel)
            return userDataModel
        }
        
        return nil
    }

    func updateUser(_ user: UserDataModel) async throws {
        if let cachedUser = try await localCache.fetchUserByID(user.id) {
            guard let fetchedUser = try await networkService.fetchUserByID(user.id) else {
                throw NSError(domain: "User not found", code: 404)
            }
            user.update(from: fetchedUser)
            try await localCache.saveUser(user)
        } else {
            throw NSError(domain: "User not found in cache", code: 404)
        }
    }

    func saveUser(_ user: UserDataModel) async throws {
        try await localCache.saveUser(user)
        try await networkService.updateUser(User(from: user))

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


import SwiftData
import Foundation

actor UserLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchUsers() async throws -> [UserDataModel] {
        let descriptor = FetchDescriptor<UserDataModel>()
        return try modelContext.fetch(descriptor)
    }

    func fetchUserByID(_ userID: String) async throws -> UserDataModel? {
        let descriptor = FetchDescriptor<UserDataModel>(predicate: #Predicate { $0.id == userID })
        return try modelContext.fetch(descriptor).first
    }

    func saveUser(_ user: UserDataModel) async throws {
        modelContext.insert(user)
        try modelContext.save()
    }

    func saveUsers(_ users: [UserDataModel]) async throws {
        for user in users {
            modelContext.insert(user)
        }
        try modelContext.save()
    }
}

import Foundation
import Amplify

protocol UserNetworkService {
    func fetchUsers() async throws -> [User]
    func fetchUserByID(_ userID: String) async throws -> User?
    func updateUser(_ user: User) async throws
}

final class DefaultUserNetworkService: UserNetworkService {
    
    func fetchUsers() async throws -> [User] {
        do {
            let result = try await Amplify.API.query(request: .list(User.self))
            switch result {
            case .success(let users):
                return users.elements
            case .failure(let error):
                throw error
            }
        } catch {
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

extension User {
    init(from model: UserDataModel) {
        self.id = model.id
        self.displayName = model.displayName
        self.firstName = model.firstName
        self.middleName = model.middleName
        self.lastName = model.lastName
        self.email = model.email
        self.ageGroup = model.ageGroup
        self.gender = model.gender
        self.phone = model.phone
        self.avatar = model.avatar
        self.smoking = model.smoking
        self.alcohol = model.alcohol
        self.activity = model.activity
        self.birthday = model.birthday
        self.height = model.height
        self.weight = model.weight
        self.medicalConditions = model.medicalConditions
        self.medications = model.medications
        self.allergies = model.allergies
        self.additionalInfo = model.additionalInfo
        self.owner = model.owner
    }
}
