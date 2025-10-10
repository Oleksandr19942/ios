//
//  MockUserRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 21.05.2025.
//


import Foundation

final class MockUserRepository: UserRepository {
    
    private var mockUsers: [UserDataModel] = [
        UserDataModel(id: "1", displayName: "Alice", gender: "Female", birthday: ""),
        UserDataModel(id: "2", displayName: "Bob", gender: "Male", birthday: "")
    ]
    
    private var activeUserID: String? = "1"
    
    func fetchUsers() async throws -> [UserDataModel] {
        return mockUsers
    }
    
    func fetchUserByID(_ userID: String) async throws -> UserDataModel? {
        return mockUsers.first { $0.id == userID }
    }
    
    func saveUser(_ user: UserDataModel) async throws {
        if let index = mockUsers.firstIndex(where: { $0.id == user.id }) {
            mockUsers[index] = user
        } else {
            mockUsers.append(user)
        }
    }
    
    func updateUser(_ user: UserDataModel) async throws -> UserDataModel {
        if let index = mockUsers.firstIndex(where: { $0.id == user.id }) {
            mockUsers[index] = user
            return user
        } else {
            throw NSError(domain: "MockUserRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "User not found"])
        }
    }
    
    func fetchActiveAccount() async throws -> UserDataModel? {
        guard let id = activeUserID else { return nil }
        return try await fetchUserByID(id)
    }
    
    func saveActiveAccount(userID: String) throws {
        activeUserID = userID
    }
}
