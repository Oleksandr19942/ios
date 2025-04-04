//
//  ImageCacheManager.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.04.2025.
//

import Foundation
import UIKit
import Amplify

struct ImageCacheManager {
    private let fileManager = FileManager.default
    private let cacheDirectory: URL
    
    init() {
        cacheDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!.appendingPathComponent("ImageCache")
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true, attributes: nil)
    }
    
    func imageExists(for url: String) -> Bool {
        let key = extractKey(from: url)
        let fileName = key.md5()
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        let exists = fileManager.fileExists(atPath: fileURL.path)
        print("Перевірка кешу для \(key): \(exists ? "знайдено в кеші" : "не знайдено в кеші")")
        return exists
    }
    
    func getImage(for url: String) -> UIImage? {
        let key = extractKey(from: url)
        let fileName = key.md5()
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        if let data = try? Data(contentsOf: fileURL) {
//            print("Взято з кешу: \(key)")
            return UIImage(data: data)
        }
        print("Не вдалося взяти з кешу: \(key)")
        return nil
    }
    
    func saveImage(_ image: UIImage, for key: String) {
        let fileName = key.md5()
        let fileURL = cacheDirectory.appendingPathComponent(fileName)
        if let data = image.pngData() {
            try? data.write(to: fileURL)
//            print("Збережено в кеш: \(key)")
        }
    }
    
    func downloadAndSaveImage(from url: String) async throws -> UIImage {
        let key = extractKey(from: url)
        let data = try await Amplify.Storage.downloadData(key: key).value
        if let image = UIImage(data: data) {
            saveImage(image, for: key)
            return image
        } else {
            throw NSError(domain: "ImageCache", code: 0, userInfo: [NSLocalizedDescriptionKey: "Не вдалося створити зображення з даних для \(key)"])
        }
    }
    
    private func extractKey(from url: String) -> String {
        if url.contains("amazonaws.com") {
            let components = url.split(separator: "/")
            if let startIndex = components.firstIndex(where: { $0.contains("amazonaws.com") }) {
                let key = components[(startIndex + 1)...].joined(separator: "/")
                return key.replacingOccurrences(of: "public/", with: "")
            }
        }
        return url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }
}

extension String {
    func md5() -> String {
        return self.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? self
    }
}
