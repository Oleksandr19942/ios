//
//  UserNetworkService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import Foundation

protocol UserNetworkService {
    func fetchUsers() async throws -> [User]
    func fetchUserByID(_ userID: String) async throws -> User?
    func updateUser(_ user: User) async throws
}
