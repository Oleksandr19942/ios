//
//  MockUserRepository.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import Foundation
@testable import _ndOpinion

final class MockUserRepository: UserRepository {
    
    // MARK: - Test Data
    var users: [UserDataModel] = []
    var userByID: [String: UserDataModel] = [:]
    var activeAccount: UserDataModel?
    var savedActiveAccountID: String?
    
    // MARK: - Error Simulation
    var shouldThrowError: Bool = false
    var errorToThrow: Error = NSError(domain: "MockUserRepository", code: -1, userInfo: nil)
    
    // MARK: - Call Tracking
    var fetchUsersCallCount = 0
    var fetchUserByIDCallCount = 0
    var fetchUserByIDArguments: [String] = []
    var saveUserCallCount = 0
    var updateUserCallCount = 0
    var updateUserArguments: [UserDataModel] = []
    var fetchActiveAccountCallCount = 0
    var saveActiveAccountCallCount = 0
    var saveActiveAccountArguments: [String] = []
    
    // MARK: - UserRepository Protocol
    
    func fetchUsers() async throws -> [UserDataModel] {
        fetchUsersCallCount += 1
        if shouldThrowError {
            throw errorToThrow
        }
        return users
    }
    
    func fetchUserByID(_ userID: String) async throws -> UserDataModel? {
        fetchUserByIDCallCount += 1
        fetchUserByIDArguments.append(userID)
        if shouldThrowError {
            throw errorToThrow
        }
        return userByID[userID]
    }
    
    func saveUser(_ user: UserDataModel) async throws {
        saveUserCallCount += 1
        if shouldThrowError {
            throw errorToThrow
        }
        users.append(user)
        userByID[user.id] = user
    }
    
    func updateUser(_ user: UserDataModel) async throws -> UserDataModel {
        updateUserCallCount += 1
        updateUserArguments.append(user)
        if shouldThrowError {
            throw errorToThrow
        }
        userByID[user.id] = user
        return user
    }
    
    func fetchActiveAccount() async throws -> UserDataModel? {
        fetchActiveAccountCallCount += 1
        if shouldThrowError {
            throw errorToThrow
        }
        return activeAccount
    }
    
    func saveActiveAccount(userID: String) throws {
        saveActiveAccountCallCount += 1
        saveActiveAccountArguments.append(userID)
        if shouldThrowError {
            throw errorToThrow
        }
        savedActiveAccountID = userID
    }
    
    // MARK: - Test Helpers
    
    func reset() {
        users = []
        userByID = [:]
        activeAccount = nil
        savedActiveAccountID = nil
        shouldThrowError = false
        fetchUsersCallCount = 0
        fetchUserByIDCallCount = 0
        fetchUserByIDArguments = []
        saveUserCallCount = 0
        updateUserCallCount = 0
        updateUserArguments = []
        fetchActiveAccountCallCount = 0
        saveActiveAccountCallCount = 0
        saveActiveAccountArguments = []
    }
    
    func setupUser(_ user: UserDataModel) {
        users.append(user)
        userByID[user.id] = user
    }
}
