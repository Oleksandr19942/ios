//
//  DefaultFileRepository.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 09.09.2025.
//

import SwiftData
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
    
    func fetchFiles(byUserId userId: String) async throws -> [FileDataModel] {
        do {
            return try await fetchAndCacheFromNetwork(byUserId: userId)
        } catch {
            Crashlytics.crashlytics().log("fetchFiles network failed for user \(userId), fallback to cache: \(error.localizedDescription)")

            if let cachedFiles = try? await localCache.fetchFiles(byUserId: userId), !cachedFiles.isEmpty {
                return cachedFiles
            }

            throw error
        }
    }
    
    private func fetchAndCacheFromNetwork(byUserId userId: String) async throws -> [FileDataModel] {
        let networkFiles = try await networkService.fetchFiles(byUserId: userId)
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
