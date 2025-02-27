//
//  MediaLoaderViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI
import Amplify

class MediaLoaderViewModel: ObservableObject {
    @Published var image: UIImage?
    @Published var pdfData: Data?
    let fileKey: String
    
    init(fileUrl: String) {
        self.fileKey = Self.extractFileKey(from: fileUrl)
        loadFile()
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
        Task {
            do {
                let finalKey = fileKey
                let options = StorageDownloadDataRequest.Options(accessLevel: .guest)
                if finalKey.lowercased().hasSuffix(".jpg") || finalKey.lowercased().hasSuffix(".jpeg") || finalKey.lowercased().hasSuffix(".png") {
                    let data = try await Amplify.Storage.downloadData(key: finalKey, options: options).value
                    if let uiImage = UIImage(data: data) {
                        await MainActor.run {
                            self.image = uiImage
                        }
                    }
                } else if finalKey.lowercased().hasSuffix(".pdf") {
                    let data = try await Amplify.Storage.downloadData(key: finalKey, options: options).value
                    await MainActor.run {
                        self.pdfData = data
                    }
                    print("PDF file downloaded with size: \(data.count) bytes.")
                }
            } catch {
                print("Failed to load file: \(error)")
            }
        }
    }
}
