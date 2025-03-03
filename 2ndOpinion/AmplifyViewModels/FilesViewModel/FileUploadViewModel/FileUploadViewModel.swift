//
//  FileUploadViewModel.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 05.02.2025.
//

import Foundation
import Amplify

class FileUploadViewModel: ObservableObject {
    @Published var isUploading = false
    @Published var uploadProgress: Double = 0.0
    @Published var uploadError: Error? = nil
    @Published var uploadSuccess = false
    @Published var uploadedFileUrl: [URL] = []
    @Published var uploadedFileMapping: [URL: URL] = [:]
    @Published var uploadedFilePaths: [URL: String] = [:]
    
     var uploadedFileURLs: Set<URL> = []
    
    func uploadFile(fileURL: URL, fileName: String, userId: String, chatId: String) {
        DispatchQueue.main.async {
            self.isUploading = true
            self.uploadError = nil
            self.uploadProgress = 0.0
            self.uploadSuccess = false
        }
        let filePath = "public/users/\(userId)/chats/\(chatId)/files/\(fileName)"
        
        let uploadTask = Amplify.Storage.uploadFile(
            path: .fromString(filePath),
            local: fileURL
        )
        
        Task {
            do {
                for await progress in await uploadTask.progress {
                    DispatchQueue.main.async {
                        self.uploadProgress = progress.fractionCompleted
                    }
                }
                
                let uploadedFilePath = try await uploadTask.value
                let url = try await Amplify.Storage.getURL(path: .fromString(uploadedFilePath))
                
                if let cleanUrl = url.deletingQueryParameters() {
                    DispatchQueue.main.async {
                        self.uploadSuccess = true
                        self.isUploading = false
                        self.uploadedFileUrl.append(cleanUrl)
                        self.uploadedFilePaths[fileURL] = uploadedFilePath
                        self.uploadedFileMapping[fileURL] = cleanUrl
                        self.uploadedFileURLs.insert(fileURL)
                        print("Upload completed: \(cleanUrl.absoluteString)")
                    }
                }
                
            } catch {
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.isUploading = false
                    print("Upload failed: \(error.localizedDescription)")
                }
            }
        }
    }
}

extension URL {
    func deletingQueryParameters() -> URL? {
        var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
        components?.query = nil
        return components?.url
    }
}




