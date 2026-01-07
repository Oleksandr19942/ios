//
//  DefaultFileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import SwiftData
import SwiftUI
import Amplify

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
            print("✅ Retrieved \(cachedFiles.count) files from SwiftData cache for userId: \(userId)")
            
            if !cachedFiles.isEmpty {
                Task {
                    await refreshCacheIfNeeded(byUserId: userId, query: query, limit: limit)
                }
                return cachedFiles
            }
            
            return try await fetchAndCacheFromNetwork(byUserId: userId, query: query, limit: limit)
        } catch {
            print("⚠️ Local cache error, falling back to network: \(error.localizedDescription)")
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
            print("⚠️ Failed to delete old cache before saving: \(error.localizedDescription)")
        }

        for file in fileDataModels {
            modelContext.insert(file)
        }
        do {
            try modelContext.save()
            print("✅ Saved \(fileDataModels.count) files to SwiftData cache for userId: \(userId)")
        } catch {
            print("⚠️ Failed to save to SwiftData: \(error.localizedDescription)")
        }

        print("✅ Fetched and cached \(fileDataModels.count) files from network for userId: \(userId)")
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
                print("ℹ️ Cache is up-to-date for userId: \(userId)")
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
            print("✅ Background refresh: updated \(fileDataModels.count) files in SwiftData cache for userId: \(userId)")
        } catch {
            print("⚠️ Background refresh failed: \(error.localizedDescription)")
        }
    }
    
    func deleteFile(fileId: String) async throws {
        do {
            try await networkService.deleteFile(fileId: fileId)
            print("✅ File deleted from network: \(fileId)")
            
            try await localCache.deleteFile(fileId: fileId)
            print("✅ File deleted from local cache: \(fileId)")
        } catch {
            print("⚠️ Error deleting file: \(error.localizedDescription)")
            throw error
        }
    }
}

