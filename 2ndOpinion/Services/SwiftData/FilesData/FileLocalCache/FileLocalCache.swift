//
//  FileLocalCache.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import SwiftData
import Foundation
import FirebaseCrashlytics

actor FileLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchFiles(byUserId userId: String) async throws -> [FileDataModel] {
        let descriptor = FetchDescriptor<FileDataModel>(
            predicate: #Predicate {
                $0.userId == userId
            }
        )

        do {
            let fetchedFiles = try modelContext.fetch(descriptor)
            return fetchedFiles.filter { $0.isDeleted != true }
        } catch {
            Crashlytics.crashlytics().log("FileLocalCache.fetchFiles failed for user \(userId): \(error.localizedDescription)")
            throw error
        }
    }

    func fetchFiles(byChatId chatId: String) async throws -> [FileDataModel] {
        let descriptor = FetchDescriptor<FileDataModel>(
            predicate: #Predicate {
                $0.chatId == chatId
            }
        )

        do {
            let fetchedFiles = try modelContext.fetch(descriptor)
            return fetchedFiles.filter { $0.isDeleted != true }
        } catch {
            Crashlytics.crashlytics().log("FileLocalCache.fetchFiles failed for chat \(chatId): \(error.localizedDescription)")
            throw error
        }
    }

    func deleteFile(fileId: String) async throws {
        let descriptor = FetchDescriptor<FileDataModel>(predicate: #Predicate { $0.id == fileId })
        if let fileToDelete = try modelContext.fetch(descriptor).first {
            modelContext.delete(fileToDelete)
            try modelContext.save()
        } else {
            Crashlytics.crashlytics().log("FileLocalCache.deleteFile: file not found for id \(fileId)")
            throw FileCacheError.fileNotFound
        }
    }
}

enum FileCacheError: Error {
    case fileNotFound
}
