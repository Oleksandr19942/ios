//
//  DefaultFileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//


//
//  DefaultFileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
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
    
    func fetchFiles(byChatId chatId: String, query: String? = nil, limit: Int? = nil) async throws -> [FileDataModel] {
        do {
            let cachedFiles = try await localCache.fetchFiles(byChatId: chatId, query: query, limit: limit)
            print("✅ Retrieved \(cachedFiles.count) files from SwiftData cache for chatId: \(chatId)")
            
            if !cachedFiles.isEmpty {
                Task {
                    await refreshCacheIfNeeded(byChatId: chatId, query: query, limit: limit)
                }
                return cachedFiles
            }
            
            return try await fetchAndCacheFromNetwork(byChatId: chatId, query: query, limit: limit)
        } catch {
            print("⚠️ Local cache error, falling back to network: \(error.localizedDescription)")
            return try await fetchAndCacheFromNetwork(byChatId: chatId, query: query, limit: limit)
        }
    }
    
    private func fetchAndCacheFromNetwork(byChatId chatId: String, query: String?, limit: Int?) async throws -> [FileDataModel] {
        let networkFiles = try await networkService.fetchFiles(byChatId: chatId, query: query, limit: limit)
        let fileDataModels = networkFiles.map { FileDataModel(from: $0) }
        
        let deletePredicate = #Predicate<FileDataModel> { $0.chatId == chatId }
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
            print("✅ Saved \(fileDataModels.count) files to SwiftData cache for chatId: \(chatId)")
        } catch {
            print("⚠️ Failed to save to SwiftData: \(error.localizedDescription)")
        }

        print("✅ Fetched and cached \(fileDataModels.count) files from network for chatId: \(chatId)")
        return fileDataModels
    }
    
    private func refreshCacheIfNeeded(byChatId chatId: String, query: String?, limit: Int?) async {
        do {
            var cachedDescriptor = FetchDescriptor<FileDataModel>(
                predicate: #Predicate { $0.chatId == chatId },
                sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
            )
            cachedDescriptor.fetchLimit = 1
            let cachedFiles = try modelContext.fetch(cachedDescriptor)
            let latestCachedDate = cachedFiles.first?.updatedAt
            
            let networkFiles = try await networkService.fetchFiles(byChatId: chatId, query: query, limit: limit)
            let latestNetworkDate = networkFiles.compactMap { $0.updatedAt?.foundationDate }.max()
            
            if let latestCached = latestCachedDate, let latestNetwork = latestNetworkDate, latestCached >= latestNetwork {
                print("ℹ️ Cache is up-to-date for chatId: \(chatId)")
                return
            }
            
            let fileDataModels = networkFiles.map { FileDataModel(from: $0) }
            let deletePredicate = #Predicate<FileDataModel> { $0.chatId == chatId }
            let deleteDescriptor = FetchDescriptor<FileDataModel>(predicate: deletePredicate)
            let oldFiles = try modelContext.fetch(deleteDescriptor)
            for file in oldFiles {
                modelContext.delete(file)
            }
            
            for file in fileDataModels {
                modelContext.insert(file)
            }
            try modelContext.save()
            print("✅ Background refresh: updated \(fileDataModels.count) files in SwiftData cache for chatId: \(chatId)")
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