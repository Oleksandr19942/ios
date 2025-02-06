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

    func uploadFile(fileURL: URL, fileName: String, userId: String, chatId: String) {
        DispatchQueue.main.async {
            self.isUploading = true
            self.uploadError = nil
            self.uploadProgress = 0.0
            self.uploadSuccess = false
        }
        
        // Створення шляху для завантаження на сервер
        let filePath = "users/\(userId)/chats/\(chatId)/files/\(fileName)"
        
        // Завантаження файлу в S3 через Amplify
        let uploadTask = Amplify.Storage.uploadFile(
            path: .fromString(filePath),
            local: fileURL
        )
        
        // Спостереження за прогресом завантаження
        Task {
            do {
                for await progress in await uploadTask.progress {
                    DispatchQueue.main.async {
                        self.uploadProgress = progress.fractionCompleted
                    }
                }
                
                let result = try await uploadTask.value
                DispatchQueue.main.async {
                    self.uploadSuccess = true
                    self.isUploading = false
                    print("Upload completed: \(result)")
                }
            } catch {
                DispatchQueue.main.async {
                    self.uploadError = error
                    self.isUploading = false
                }
            }
        }
    }
}


