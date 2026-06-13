//
//  FileUploadViewModel.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 05.02.2025.
//

import Foundation
import Amplify
import FirebaseCrashlytics

struct UploadedFileMetadata {
    let name: String?
    let fileSize: String?
}

class FileUploadViewModel: ObservableObject {
    @Published var ongoingUploads = 0
    @Published var uploadProgress: Double = 0.0
    @Published var uploadError: Error? = nil
    @Published var uploadSuccess = false
    @Published var uploadedFileUrl: [URL] = []
    @Published var uploadedStorageKeys: [String] = []
    @Published var uploadedSignedFileUrl: [URL] = []
    @Published var uploadedOrder: [URL] = []
    @Published var uploadedMetadataByPath: [String: UploadedFileMetadata] = [:]
    
    var isUploading: Bool {
        return ongoingUploads > 0
    }
    
    func uploadFile(fileURL: URL, fileName: String, userId: String, chatId: String) {
        let normalizedFileName = normalizeFileName(fileName)
        
        DispatchQueue.main.async {
            self.ongoingUploads += 1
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
                    self.ongoingUploads -= 1
                }
                return
            }
        }
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let localFileURL: URL
        if isSecurityScoped {
            localFileURL = tempDirectory.appendingPathComponent(normalizedFileName)
            do {
                if FileManager.default.fileExists(atPath: localFileURL.path) {
                    try FileManager.default.removeItem(at: localFileURL)
                }
                try FileManager.default.copyItem(at: fileURL, to: localFileURL)
            } catch {
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.ongoingUploads -= 1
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

        let localFileSize = formattedFileSize(for: localFileURL)
        let filePath = "public/users/\(userId)/chats/\(chatId)/files/\(normalizedFileName)"
        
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
                
                let cleanUrl = url.deletingQueryParameters() ?? url
                DispatchQueue.main.async {
                    self.uploadSuccess = true
                    self.uploadedSignedFileUrl.append(url)
                    self.uploadedFileUrl.append(cleanUrl)
                    self.uploadedStorageKeys.append(uploadedFilePath)
                    self.uploadedOrder.append(cleanUrl)
                    self.uploadedMetadataByPath[uploadedFilePath] = UploadedFileMetadata(
                        name: normalizedFileName,
                        fileSize: localFileSize
                    )
                    self.ongoingUploads -= 1
                }
                
                if isSecurityScoped {
                    try? FileManager.default.removeItem(at: localFileURL)
                }
                
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to upload file '\(normalizedFileName)': \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.ongoingUploads -= 1
                }
                if isSecurityScoped {
                    try? FileManager.default.removeItem(at: localFileURL)
                }
            }
        }
    }

    private func formattedFileSize(for url: URL) -> String? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? NSNumber else {
            return nil
        }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        return formatter.string(fromByteCount: size.int64Value)
    }

    func clearUploadedState() {
        uploadedFileUrl.removeAll()
        uploadedStorageKeys.removeAll()
        uploadedSignedFileUrl.removeAll()
        uploadedOrder.removeAll()
        uploadedMetadataByPath.removeAll()
    }
}

extension URL {
    func deletingQueryParameters() -> URL? {
        var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
        components?.query = nil
        return components?.url
    }
}
