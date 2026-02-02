//
//  MediaLoaderViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI
import Amplify
import FirebaseCrashlytics

class MediaLoaderViewModel: ObservableObject {
    @Published var image: UIImage?
    @Published var pdfData: Data?
    @Published var isLoading: Bool = false
    @Published var fileSize: Int?
    @Published var isFailed: Bool = false
    let fileKey: String?
    
    private let loadTimeout: TimeInterval = 5
    
    init(fileUrl: String) {
        self.fileKey = Self.extractFileKey(from: fileUrl)
        self.fileSize = nil
        self.isFailed = false
        loadFile()
    }
    
    init(localImage: UIImage) {
        self.fileKey = nil
        self.image = localImage
        self.isLoading = false
        self.fileSize = nil
        self.isFailed = false
    }
    
    init(localURL: URL) {
        self.fileKey = nil
        self.fileSize = nil
        self.isFailed = false
        loadLocalFile(from: localURL)
    }
    
    private static func extractFileKey(from url: String) -> String {
        let components = url.split(separator: "/")
        if let startIndex = components.firstIndex(where: { $0.contains("amazonaws.com") }) {
            let key = components[(startIndex + 1)...].joined(separator: "/")
            let finalKey = key.replacingOccurrences(of: "public/", with: "")
            return finalKey
        }
        return url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }
    
    func loadFile() {
        guard let fileKey = fileKey else { return }
        
        isFailed = false
        isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + loadTimeout) { [weak self] in
            guard let self = self else { return }
            if self.image == nil && self.pdfData == nil {
                self.isLoading = false
                self.isFailed = true
            }
        }
        
        Task {
            do {
                let options = StorageDownloadDataRequest.Options(accessLevel: .guest)
                if fileKey.lowercased().hasSuffix(".jpg") || fileKey.lowercased().hasSuffix(".jpeg") || fileKey.lowercased().hasSuffix(".png") {
                    let data = try await Amplify.Storage.downloadData(key: fileKey, options: options).value
                    if let uiImage = UIImage(data: data) {
                        await MainActor.run {
                            self.image = uiImage
                            self.fileSize = data.count
                            self.isLoading = false
                            self.isFailed = false
                        }
                    }
                } else if fileKey.lowercased().hasSuffix(".pdf") {
                    let data = try await Amplify.Storage.downloadData(key: fileKey, options: options).value
                    await MainActor.run {
                        self.pdfData = data
                        self.fileSize = data.count
                        self.isLoading = false
                        self.isFailed = false
                    }
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to load file with key '\(fileKey)': \(error.localizedDescription)")
                await MainActor.run {
                    self.isLoading = false
                    self.isFailed = true
                }
            }
        }
    }
    
    private func loadLocalFile(from url: URL) {
        Task {
            await MainActor.run {
                self.isLoading = true
            }
            let shouldStopAccess = url.startAccessingSecurityScopedResource()
            defer {
                if shouldStopAccess {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            do {
                let data = try Data(contentsOf: url)
                if url.pathExtension.lowercased() == "pdf" {
                    await MainActor.run {
                        self.pdfData = data
                        self.isLoading = false
                    }
                } else if let image = UIImage(data: data) {
                    await MainActor.run {
                        self.image = image
                        self.isLoading = false
                    }
                    print("Local image loaded.")
                } else {
                    await MainActor.run {
                        self.isLoading = false
                    }
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Failed to load local file: \(error.localizedDescription)")
                await MainActor.run {
                    self.isLoading = false
                }
            }
        }
    }
}
