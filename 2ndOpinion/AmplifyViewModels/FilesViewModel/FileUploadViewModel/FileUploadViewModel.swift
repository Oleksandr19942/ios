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
    @Published var uploadedOrder: [URL] = [] 
    
    var uploadedFileURLs: Set<URL> = []
    
    func uploadFile(fileURL: URL, fileName: String, userId: String, chatId: String) {
        DispatchQueue.main.async {
            self.isUploading = true
            self.uploadError = nil
            self.uploadProgress = 0.0
            self.uploadSuccess = false
        }
        
        var isSecurityScoped = false
        if fileURL.isFileURL && !fileURL.path.starts(with: FileManager.default.temporaryDirectory.path) {
            isSecurityScoped = true
            guard fileURL.startAccessingSecurityScopedResource() else {
                DispatchQueue.main.async {
                    self.uploadError = StorageError.accessDenied("Cannot access file", "Check file permissions")
                    self.isUploading = false
                    print("Failed to access security-scoped resource: \(fileURL)")
                }
                return
            }
        }
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let localFileURL: URL
        if isSecurityScoped {
            localFileURL = tempDirectory.appendingPathComponent(fileName)
            do {
                if FileManager.default.fileExists(atPath: localFileURL.path) {
                    try FileManager.default.removeItem(at: localFileURL)
                }
                try FileManager.default.copyItem(at: fileURL, to: localFileURL)
                print("File copied to local URL: \(localFileURL)")
            } catch {
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.isUploading = false
                    print("Failed to copy file: \(error.localizedDescription)")
                }
                if isSecurityScoped {
                    fileURL.stopAccessingSecurityScopedResource()
                }
                return
            }
            if isSecurityScoped {
                fileURL.stopAccessingSecurityScopedResource()
            }
        } else {
            localFileURL = fileURL
        }
        
        let filePath = "public/users/\(userId)/chats/\(chatId)/files/\(fileName)"
        
        let uploadTask = Amplify.Storage.uploadFile(
            path: .fromString(filePath),
            local: localFileURL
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
                        self.uploadedOrder.append(cleanUrl)
                        print("Upload completed: \(cleanUrl.absoluteString)")
                    }
                }
                
                if isSecurityScoped {
                    try? FileManager.default.removeItem(at: localFileURL)
                }
                
            } catch {
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.isUploading = false
                    print("Upload failed: \(error.localizedDescription)")
                }
                if isSecurityScoped {
                    try? FileManager.default.removeItem(at: localFileURL)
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




