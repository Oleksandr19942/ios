//
//  FileListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.02.2025.
//

import Amplify
import Foundation
import FirebaseCrashlytics

@MainActor
class FileListViewModel: ObservableObject {
    @Published var files: [FileDataModel] = [] 
    @Published var isLoading: Bool = false
    @Published var isDeleteFile: Bool = false
    @Published var errorMessage: String?
    
    private let fileRepository: FileRepository
    
    init(fileRepository: FileRepository) {
        self.fileRepository = fileRepository
    }
    
    func fetchFiles(byUserId userId: String, query: String? = nil, limit: Int? = nil) async {
        self.isLoading = true
        self.errorMessage = nil
        defer { self.isLoading = false }
        
        do {
            let fetchedFiles = try await fileRepository.fetchFiles(byUserId: userId, query: query, limit: limit)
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

    func appendUploadedFiles(urls: [String], userId: String, chatId: String, createdAt: Date = Date()) {
        guard !urls.isEmpty else { return }
        let existingPaths = Set(files.compactMap { $0.path })
        let newFiles = urls
            .filter { !existingPaths.contains($0) }
            .map { url in
                FileDataModel(
                    userId: userId,
                    name: URL(string: url)?.lastPathComponent,
                    fileType: inferredFileType(from: url),
                    path: url,
                    createdAt: createdAt,
                    updatedAt: createdAt,
                    chatId: chatId
                )
            }

        guard !newFiles.isEmpty else { return }
        files.insert(contentsOf: newFiles, at: 0)
        files.sort {
            let lhsDate = $0.updatedAt ?? $0.createdAt ?? .distantPast
            let rhsDate = $1.updatedAt ?? $1.createdAt ?? .distantPast
            return lhsDate > rhsDate
        }
    }

    private func inferredFileType(from urlString: String) -> String? {
        guard let url = URL(string: urlString) else { return nil }
        let ext = url.pathExtension.lowercased()
        if ["jpg", "jpeg", "png", "heic", "webp", "gif"].contains(ext) {
            return "image/\(ext)"
        }
        if ext == "pdf" {
            return "application/pdf"
        }
        return nil
    }
}
