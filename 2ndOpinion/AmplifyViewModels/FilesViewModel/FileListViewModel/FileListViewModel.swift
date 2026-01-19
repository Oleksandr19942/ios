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
            self.files = Array(fetchedFiles.reversed())
        } catch {
            self.errorMessage = "Failed to fetch files: \(error.localizedDescription)"
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log(
                "Error in fetchFiles (userId: \(userId)): \(error.localizedDescription)"
            )
        }
    }
    
    func deleteFile(fileId: String) async {
        self.isLoading = true
        self.errorMessage = nil
        defer { self.isLoading = false }
        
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
}
