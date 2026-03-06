//
//  UserLocalCache.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.02.2025.
//

import SwiftData
import Foundation

@MainActor
final class UserLocalCache {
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
        let userId = user.id
        let existing = try modelContext.fetch(FetchDescriptor<UserDataModel>(
            predicate: #Predicate<UserDataModel> { $0.id == userId }
        )).first
        if let existing = existing {
            if existing !== user {
                existing.update(from: user)
            }
        } else {
            modelContext.insert(user)
        }
        try modelContext.save()
    }

    func saveUsers(_ users: [UserDataModel]) async throws {
        for user in users {
            let userId = user.id
            let existing = try modelContext.fetch(FetchDescriptor<UserDataModel>(
                predicate: #Predicate<UserDataModel> { $0.id == userId }
            )).first
            if let existing = existing {
                if existing !== user {
                    existing.update(from: user)
                }
            } else {
                modelContext.insert(user)
            }
        }
        try modelContext.save()
    }
}
