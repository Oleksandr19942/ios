//
//  DefaultFileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import SwiftData
import SwiftUI
import Amplify
import FirebaseCrashlytics

final class DefaultFileRepository: FileRepository {
    private let networkService: FileNetworkService
    private let localCache: FileLocalCache
    private let modelContext: ModelContext
    
    init(networkService: FileNetworkService, localCache: FileLocalCache, modelContext: ModelContext) {
        self.networkService = networkService
        self.localCache = localCache
        self.modelContext = modelContext
    }
    
    func fetchFiles(byUserId userId: String, query: String? = nil, limit: Int? = nil) async throws -> [FileDataModel] {
        do {
            let cachedFiles = try await localCache.fetchFiles(byUserId: userId, query: query, limit: limit)
            if !cachedFiles.isEmpty {
                Task {
                    await refreshCacheIfNeeded(byUserId: userId, query: query, limit: limit)
                }
                return cachedFiles
            }
            return try await fetchAndCacheFromNetwork(byUserId: userId, query: query, limit: limit)
        } catch {
            Crashlytics.crashlytics().log("fetchFiles local cache read failed for user \(userId), fallback to network: \(error.localizedDescription)")
            return try await fetchAndCacheFromNetwork(byUserId: userId, query: query, limit: limit)
        }
    }
    
    private func fetchAndCacheFromNetwork(byUserId userId: String, query: String?, limit: Int?) async throws -> [FileDataModel] {
        let networkFiles = try await networkService.fetchFiles(byUserId: userId, query: query, limit: limit)
        let fileDataModels = networkFiles.map { FileDataModel(from: $0) }
        
        let deletePredicate = #Predicate<FileDataModel> { $0.userId == userId }
        let deleteDescriptor = FetchDescriptor<FileDataModel>(predicate: deletePredicate)
        do {
            let oldFiles = try modelContext.fetch(deleteDescriptor)
            for file in oldFiles {
                modelContext.delete(file)
            }
        } catch {
            Crashlytics.crashlytics().log("Failed to clear old file cache for user \(userId): \(error.localizedDescription)")
        }

        for file in fileDataModels {
            modelContext.insert(file)
        }
        do {
            try modelContext.save()
        } catch {
            Crashlytics.crashlytics().log("Failed to save files to SwiftData for user \(userId): \(error.localizedDescription)")
        }
        return fileDataModels
    }
    
    private func refreshCacheIfNeeded(byUserId userId: String, query: String?, limit: Int?) async {
        do {
            var cachedDescriptor = FetchDescriptor<FileDataModel>(
                predicate: #Predicate { $0.userId == userId },
                sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
            )
            cachedDescriptor.fetchLimit = 1
            let cachedFiles = try modelContext.fetch(cachedDescriptor)
            let latestCachedDate = cachedFiles.first?.updatedAt
            
            let networkFiles = try await networkService.fetchFiles(byUserId: userId, query: query, limit: limit)
            let latestNetworkDate = networkFiles.compactMap { $0.updatedAt?.foundationDate }.max()
            
            if let latestCached = latestCachedDate, let latestNetwork = latestNetworkDate, latestCached >= latestNetwork {
                return
            }
            
            let fileDataModels = networkFiles.map { FileDataModel(from: $0) }
            let deletePredicate = #Predicate<FileDataModel> { $0.userId == userId }
            let deleteDescriptor = FetchDescriptor<FileDataModel>(predicate: deletePredicate)
            let oldFiles = try modelContext.fetch(deleteDescriptor)
            for file in oldFiles {
                modelContext.delete(file)
            }
            
            for file in fileDataModels {
                modelContext.insert(file)
            }
            try modelContext.save()
        } catch {
            Crashlytics.crashlytics().log("Background file cache refresh failed for user \(userId): \(error.localizedDescription)")
        }
    }
    
    func deleteFile(fileId: String) async throws {
        try await networkService.deleteFile(fileId: fileId)
        do {
            try await localCache.deleteFile(fileId: fileId)
        } catch FileCacheError.fileNotFound {
            return
        } catch {
            throw error
        }
    }
}
