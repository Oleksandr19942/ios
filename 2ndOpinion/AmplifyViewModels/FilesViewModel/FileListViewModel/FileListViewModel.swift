//
//  FileListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.02.2025.
//

import Foundation
import SwiftData
import FirebaseCrashlytics

@MainActor
class FileListViewModel: ObservableObject {
    @Published var files: [FileDataModel] = [] 
    @Published var isLoading: Bool = false
    @Published var isDeleteFile: Bool = false
    @Published var errorMessage: String?
    
    private let fileRepository: FileRepository
    private let modelContext: ModelContext
    
    init(fileRepository: FileRepository, modelContext: ModelContext) {
        self.fileRepository = fileRepository
        self.modelContext = modelContext
    }
    
    func fetchFiles(byUserId userId: String) async {
        self.isLoading = true
        self.errorMessage = nil
        defer { self.isLoading = false }
        
        do {
            let fetchedFiles = try await fileRepository.fetchFiles(byUserId: userId)
            self.files = fetchedFiles.sorted {
                let lhsDate = $0.updatedAt ?? $0.createdAt ?? .distantPast
                let rhsDate = $1.updatedAt ?? $1.createdAt ?? .distantPast
                return lhsDate > rhsDate
            }
        } catch {
            self.errorMessage = "Failed to fetch files: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Error in fetchFiles (userId: \(userId)): \(error.localizedDescription)"
            )
        }
    }
    
    func deleteFile(fileId: String) async {
        self.isDeleteFile = true
        self.errorMessage = nil
        defer { self.isDeleteFile = false }
        
        do {
            try await fileRepository.deleteFile(fileId: fileId)
            if let index = self.files.firstIndex(where: { $0.id == fileId }) {
                self.files.remove(at: index)
            }
        } catch {
            self.errorMessage = "Failed to delete file: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Error in deleteFile (fileId: \(fileId)): \(error.localizedDescription)"
            )
        }
    }

    func appendUploadedFiles(
        urls: [String],
        userId: String,
        chatId: String,
        createdAt: Date = Date(),
        uploadedMetadataByPath: [String: UploadedFileMetadata] = [:]
    ) {
        guard !urls.isEmpty else { return }
        var seenPaths = Set<String>()
        let normalizedURLs = urls
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .filter { seenPaths.insert($0).inserted }
        let existingPaths = Set(files.compactMap { $0.path }).union(storedPaths(for: normalizedURLs))
        let newFiles: [FileDataModel] = normalizedURLs
            .filter { !existingPaths.contains($0) }
            .map { url in
                let metadata = uploadedMetadataByPath[url]
                return FileDataModel(
                    userId: userId,
                    name: metadata?.name ?? URL(string: url)?.lastPathComponent,
                    fileType: inferredFileType(from: url),
                    path: url,
                    fileSize: metadata?.fileSize,
                    createdAt: createdAt,
                    updatedAt: createdAt,
                    chatId: chatId
                )
            }

        guard !newFiles.isEmpty else { return }
        for file in newFiles {
            modelContext.insert(file)
        }
        do {
            try modelContext.save()
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to persist uploaded file placeholders: \(error.localizedDescription)")
        }
        files.insert(contentsOf: newFiles, at: 0)
        files.sort {
            let lhsDate = $0.updatedAt ?? $0.createdAt ?? .distantPast
            let rhsDate = $1.updatedAt ?? $1.createdAt ?? .distantPast
            return lhsDate > rhsDate
        }
    }

    private func storedPaths(for urls: [String]) -> Set<String> {
        var persistedPaths = Set<String>()

        for url in urls {
            let normalizedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalizedURL.isEmpty else { continue }

            let descriptor = FetchDescriptor<FileDataModel>(
                predicate: #Predicate { $0.path == normalizedURL }
            )
            if let records = try? modelContext.fetch(descriptor),
               !records.isEmpty {
                persistedPaths.insert(normalizedURL)
            }
        }

        return persistedPaths
    }

    private func inferredFileType(from urlString: String) -> String? {
        FileTypeResolver.mimeType(from: urlString)
    }
}
