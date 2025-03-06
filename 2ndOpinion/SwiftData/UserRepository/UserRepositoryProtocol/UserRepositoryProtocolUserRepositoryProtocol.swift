//
//  UserRepositoryProtocolUserRepositoryProtocol.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import Foundation

protocol UserRepository {
    func fetchUsers() async throws -> [UserDataModel]
    func fetchUserByID(_ userID: String) async throws -> UserDataModel?
    func saveUser(_ user: UserDataModel) async throws
    func updateUser(_ user: UserDataModel) async throws -> UserDataModel
    func fetchActiveAccount() async throws -> UserDataModel?
    func saveActiveAccount(userID: String) throws
}
