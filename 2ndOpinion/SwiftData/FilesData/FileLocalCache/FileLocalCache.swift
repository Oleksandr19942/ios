//
//  FileLocalCache.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.03.2025.
//

import SwiftData
import Foundation

actor FileLocalCache {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchFiles(byChatId chatId: String, query: String? = nil, limit: Int? = nil) async throws -> [FileDataModel] {
        print("Fetching files for chatId: \(chatId)")
        var predicate: Predicate<FileDataModel> = #Predicate { $0.chatId == chatId }
        
        if let query = query, !query.isEmpty {
            predicate = #Predicate {
                $0.chatId == chatId && ($0.name?.contains(query) ?? false)
            }
        }
        
        var descriptor = FetchDescriptor<FileDataModel>(predicate: predicate)
        if let limit = limit {
            descriptor.fetchLimit = limit
        }
        
        do {
            let fetchedFiles = try modelContext.fetch(descriptor)
            print("Successfully fetched \(fetchedFiles.count) files from SwiftData for chatId: \(chatId)")
            return fetchedFiles
        } catch {
            print("Failed to fetch files from SwiftData: \(error.localizedDescription)")
            throw error
        }
    }

    func deleteFile(fileId: String) async throws {
        print("Deleting file with id: \(fileId)")
        let descriptor = FetchDescriptor<FileDataModel>(predicate: #Predicate { $0.id == fileId })
        if let fileToDelete = try modelContext.fetch(descriptor).first {
            modelContext.delete(fileToDelete)
            try modelContext.save()
            print("Successfully deleted file with id: \(fileId)")
        } else {
            print("File with id \(fileId) not found")
            throw FileCacheError.fileNotFound
        }
    }
}

enum FileCacheError: Error {
    case fileNotFound
}
