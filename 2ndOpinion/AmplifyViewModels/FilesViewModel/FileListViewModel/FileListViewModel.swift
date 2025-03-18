//
//  FileListViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.02.2025.
//

import Amplify
import Foundation
import SwiftData
import SwiftUI

class FileListViewModel: ObservableObject {
    @Published var files: [FileDataModel] = [] 
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let fileRepository: FileRepository
    
    init(fileRepository: FileRepository) {
        self.fileRepository = fileRepository
    }
    
    func fetchFiles(byChatId chatId: String, query: String? = nil, limit: Int? = nil) async {
        print("Fetching files for chatId: \(chatId)")
        
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            let fetchedFiles = try await fileRepository.fetchFiles(byChatId: chatId, query: query, limit: limit)
            await MainActor.run {
                print("Files before filtering: \(fetchedFiles.count)")
                for file in fetchedFiles {
                    print("File ID: \(file.id), isDeleted: \(String(describing: file.isDeleted))")
                }
                
                self.files = fetchedFiles
                
                print("Files after filtering: \(self.files.count)")
                for file in self.files {
                    print("Filtered File ID: \(file.id), isDeleted: \(String(describing: file.isDeleted))")
                }
                
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Failed to fetch files: \(error.localizedDescription)"
                print("Failed to fetch files: \(error.localizedDescription)")
                print("Full error: \(error)")
                if let underlyingError = (error as NSError).userInfo[NSUnderlyingErrorKey] as? Error {
                    print("Underlying error: \(underlyingError)")
                }
            }
        }
    }
    
    func deleteFile(fileId: String) async {
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        do {
            try await fileRepository.deleteFile(fileId: fileId)
            await MainActor.run {
                if let index = self.files.firstIndex(where: { $0.id == fileId }) {
                    self.files.remove(at: index)
                }
                self.isLoading = false
                print("Successfully deleted file with id: \(fileId)")
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Failed to delete file: \(error.localizedDescription)"
                print("Failed to delete file: \(error.localizedDescription)")
            }
        }
    }
}
