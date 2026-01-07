//
//  FileListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.02.2025.
//

import Amplify
import Foundation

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
            print("Files after filtering: \(self.files.count)")
        } catch {
            self.errorMessage = "Failed to fetch files: \(error.localizedDescription)"
            print("Full error: \(error)")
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
            print("Successfully deleted file with id: \(fileId)")
        } catch {
            self.errorMessage = "Failed to delete file: \(error.localizedDescription)"
            print("Failed to delete file: \(error.localizedDescription)")
        }
    }
}
