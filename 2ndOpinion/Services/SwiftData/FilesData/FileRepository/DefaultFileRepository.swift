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
            return try await fetchAndCacheFromNetwork(for: .user(userId))
        } catch {
            Crashlytics.crashlytics().log("fetchFiles network failed for user \(userId), fallback to cache: \(error.localizedDescription)")

            if let cachedFiles = try? await localCache.fetchFiles(byUserId: userId), !cachedFiles.isEmpty {
                return cachedFiles
            }

            throw error
        }
    }

    func fetchFiles(byChatId chatId: String) async throws -> [FileDataModel] {
        do {
            return try await fetchAndCacheFromNetwork(for: .chat(chatId))
        } catch {
            Crashlytics.crashlytics().log("fetchFiles network failed for chat \(chatId), fallback to cache: \(error.localizedDescription)")

            if let cachedFiles = try? await localCache.fetchFiles(byChatId: chatId), !cachedFiles.isEmpty {
                return cachedFiles
            }

            throw error
        }
    }
    
    private func fetchAndCacheFromNetwork(for scope: FileFetchScope) async throws -> [FileDataModel] {
        let networkFiles: [DataFromFile]
        switch scope {
        case .user(let userId):
            networkFiles = try await networkService.fetchFiles(byUserId: userId)
        case .chat(let chatId):
            networkFiles = try await networkService.fetchFiles(byChatId: chatId)
        }

        let fileDataModels = networkFiles.map { FileDataModel(from: $0) }

        let deleteDescriptor = makeDeleteDescriptor(for: scope)
        do {
            let oldFiles = try modelContext.fetch(deleteDescriptor)
            for file in oldFiles {
                modelContext.delete(file)
            }
        } catch {
            Crashlytics.crashlytics().log("Failed to clear old file cache for \(scope.logDescription): \(error.localizedDescription)")
        }

        for file in fileDataModels {
            modelContext.insert(file)
        }
        do {
            try modelContext.save()
        } catch {
            Crashlytics.crashlytics().log("Failed to save files to SwiftData for \(scope.logDescription): \(error.localizedDescription)")
        }
        return fileDataModels
    }

    private func makeDeleteDescriptor(for scope: FileFetchScope) -> FetchDescriptor<FileDataModel> {
        switch scope {
        case .user(let userId):
            let predicate = #Predicate<FileDataModel> { $0.userId == userId }
            return FetchDescriptor<FileDataModel>(predicate: predicate)
        case .chat(let chatId):
            let predicate = #Predicate<FileDataModel> { $0.chatId == chatId }
            return FetchDescriptor<FileDataModel>(predicate: predicate)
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
