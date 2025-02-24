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
    private let fileKey: String
    
    init(fileUrl: String) {
        print("Original fileUrl received: \(fileUrl)")
        self.fileKey = Self.extractFileKey(from: fileUrl)
        print("Processed file key: \(fileKey)")
        loadFile()
    }
    
    private static func extractFileKey(from url: String) -> String {
        let components = url.split(separator: "/")
        print("URL components: \(components)")

        if let startIndex = components.firstIndex(where: { $0.contains("amazonaws.com") }) {
            let key = components[(startIndex + 1)...].joined(separator: "/")
            print("Extracted key before removing public: \(key)")
            
            let finalKey = key.replacingOccurrences(of: "public/", with: "")
            print("Processed file key: \(finalKey)")
            
            return finalKey
        }

        print("Could not extract key, returning trimmed input")
        return url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    func loadFile() {
        Task {
            do {
                let finalKey = fileKey
                print("Attempting to download file with final key: \(finalKey)")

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
                    print("PDF file downloaded with size: \(data.count) bytes.")
                }
            } catch {
                print("Failed to load file: \(error)")
            }
        }
    }
}
