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

    func fetchFiles(byUserId userId: String, query: String? = nil, limit: Int? = nil) async throws -> [FileDataModel] {
        var predicate: Predicate<FileDataModel> = #Predicate { $0.userId == userId }
        if let query = query, !query.isEmpty {
            predicate = #Predicate {
                $0.userId == userId &&
                ($0.name?.localizedStandardContains(query) ?? false)
            }
        }
        var descriptor = FetchDescriptor<FileDataModel>(predicate: predicate)
        if let limit = limit {
            descriptor.fetchLimit = limit
        }
        
        do {
            let fetchedFiles = try modelContext.fetch(descriptor)
            return fetchedFiles
        } catch {
            Crashlytics.crashlytics().log("FileLocalCache.fetchFiles failed for user \(userId): \(error.localizedDescription)")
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
