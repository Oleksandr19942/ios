//
//  MediaLoaderViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 24.02.2025.
//

import SwiftUI
import Amplify
import FirebaseCrashlytics
import PDFKit
import CryptoKit
import ImageIO

class MediaLoaderViewModel: ObservableObject {
    @Published var image: UIImage?
    @Published var pdfData: Data?
    @Published var isLoading: Bool = false
    @Published var fileSize: Int?
    @Published var isFailed: Bool = false
    let fileKey: String?
    private let storagePath: String?
    private let directURL: URL?
    private let cacheIdentifier: String?
    
    private let loadTimeout: TimeInterval = 5
    private let maxCacheableFileSize = 20 * 1024 * 1024
    private let maxTotalCacheSize = 200 * 1024 * 1024
    private let imageThumbnailMaxPixelSize: CGFloat = 2048
    
    init(fileUrl: String) {
        self.fileKey = Self.extractFileKey(from: fileUrl)
        self.storagePath = Self.extractStoragePath(from: fileUrl)
        self.directURL = URL(string: fileUrl)
        self.cacheIdentifier = Self.extractStoragePath(from: fileUrl) ?? Self.extractFileKey(from: fileUrl)
        self.fileSize = nil
        self.isFailed = false
        loadFile()
    }
    
    init(localImage: UIImage) {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.image = localImage
        self.isLoading = false
        self.fileSize = nil
        self.isFailed = false
    }
    
    init(localURL: URL) {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.fileSize = nil
        self.isFailed = false
        loadLocalFile(from: localURL)
    }

    init() {
        self.fileKey = nil
        self.storagePath = nil
        self.directURL = nil
        self.cacheIdentifier = nil
        self.fileSize = nil
        self.isFailed = false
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

    private static func extractStoragePath(from url: String) -> String? {
        guard let parsedURL = URL(string: url) else { return nil }
        let trimmedPath = parsedURL.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return trimmedPath.isEmpty ? nil : trimmedPath
    }

    private func applyLoadedData(_ data: Data) async -> Bool {
        if PDFDocument(data: data) != nil {
            let preview = Self.makePDFPreviewImage(from: data)
            await MainActor.run {
                self.image = preview
                self.pdfData = data
                self.fileSize = data.count
                self.isLoading = false
                self.isFailed = false
            }
            return true
        }

        if let uiImage = downsampledImage(from: data, maxPixelSize: imageThumbnailMaxPixelSize) ?? UIImage(data: data) {
            await MainActor.run {
                self.image = uiImage
                self.pdfData = nil
                self.fileSize = data.count
                self.isLoading = false
                self.isFailed = false
            }
            return true
        }

        return false
    }
    
    func loadFile() {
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
                if let cachedData = loadCachedData(),
                   await applyLoadedData(cachedData) {
                    return
                }
                
                if let directURL,
                   let scheme = directURL.scheme?.lowercased(),
                   scheme == "http" || scheme == "https" {
                    let (data, response) = try await URLSession.shared.data(from: directURL)
                    let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
                    #if DEBUG
                    print("📥 Direct URL load: \(directURL.absoluteString), status=\(statusCode), bytes=\(data.count)")
                    #endif
                    if (200...299).contains(statusCode) {
                        if await applyLoadedData(data) {
                            saveToCache(data)
                            return
                        }
                    }
                }

                if let storagePath, !storagePath.isEmpty {
                    do {
                        #if DEBUG
                        print("📥 Storage path load: \(storagePath)")
                        #endif
                        let data = try await Amplify.Storage.downloadData(path: .fromString(storagePath)).value
                        if await applyLoadedData(data) {
                            saveToCache(data)
                            return
                        }
                    } catch {
                        #if DEBUG
                        print("⚠️ Storage path load failed: \(storagePath), error=\(error.localizedDescription)")
                        #endif
                    }
                }

                var keyCandidates: [String] = []
                if let fileKey, !fileKey.isEmpty {
                    keyCandidates.append(fileKey)
                    if !fileKey.hasPrefix("public/") {
                        keyCandidates.append("public/\(fileKey)")
                    }
                }

                guard !keyCandidates.isEmpty else {
                    await MainActor.run {
                        self.isLoading = false
                        self.isFailed = true
                    }
                    return
                }

                let options = StorageDownloadDataRequest.Options(accessLevel: .guest)
                for key in keyCandidates {
                    do {
                        #if DEBUG
                        print("📥 Storage key load: \(key)")
                        #endif
                        let data = try await Amplify.Storage.downloadData(key: key, options: options).value
                        if await applyLoadedData(data) {
                            saveToCache(data)
                            return
                        }
                    } catch {
                        #if DEBUG
                        print("⚠️ Storage key load failed: \(key), error=\(error.localizedDescription)")
                        #endif
                        continue
                    }
                }

                await MainActor.run {
                    self.isLoading = false
                    self.isFailed = true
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

    private func loadCachedData() -> Data? {
        guard let cacheURL = cacheFileURL() else { return nil }
        let data = try? Data(contentsOf: cacheURL, options: [.mappedIfSafe])
        if data != nil {
            try? FileManager.default.setAttributes(
                [.modificationDate: Date()],
                ofItemAtPath: cacheURL.path
            )
        }
        return data
    }
    
    private func saveToCache(_ data: Data) {
        guard data.count <= maxCacheableFileSize else { return }
        guard let cacheURL = cacheFileURL() else { return }
        do {
            let directory = cacheURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
            try data.write(to: cacheURL, options: .atomic)
            trimCacheIfNeeded()
        } catch {
            #if DEBUG
            print("⚠️ Failed to cache media data: \(error.localizedDescription)")
            #endif
        }
    }
    
    private func cacheFileURL() -> URL? {
        guard
            let cacheIdentifier,
            !cacheIdentifier.isEmpty,
            let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        else {
            return nil
        }
        
        let digest = SHA256.hash(data: Data(cacheIdentifier.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        
        return cachesDirectory
            .appendingPathComponent("S3MediaCache", isDirectory: true)
            .appendingPathComponent(digest)
    }

    private func downsampledImage(from data: Data, maxPixelSize: CGFloat) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxPixelSize)
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
    
    private static func makePDFPreviewImage(from data: Data) -> UIImage? {
        guard
            let pdfDocument = PDFDocument(data: data),
            let page = pdfDocument.page(at: 0)
        else {
            return nil
        }
        return page.thumbnail(of: CGSize(width: 1024, height: 1024), for: .mediaBox)
    }

    private func trimCacheIfNeeded() {
        guard
            let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        else {
            return
        }
        
        let cacheDirectory = cachesDirectory.appendingPathComponent("S3MediaCache", isDirectory: true)
        guard let fileURLs = try? FileManager.default.contentsOfDirectory(
            at: cacheDirectory,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return
        }
        
        var files: [(url: URL, size: Int, modifiedAt: Date)] = []
        var totalSize = 0
        
        for url in fileURLs {
            guard
                let values = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey]),
                values.isRegularFile == true,
                let size = values.fileSize
            else {
                continue
            }
            let modifiedAt = values.contentModificationDate ?? .distantPast
            files.append((url: url, size: size, modifiedAt: modifiedAt))
            totalSize += size
        }
        
        guard totalSize > maxTotalCacheSize else { return }
        
        let sortedByAge = files.sorted { $0.modifiedAt < $1.modifiedAt }
        var bytesToFree = totalSize - maxTotalCacheSize
        
        for file in sortedByAge where bytesToFree > 0 {
            do {
                try FileManager.default.removeItem(at: file.url)
                bytesToFree -= file.size
            } catch {
                #if DEBUG
                print("⚠️ Failed to remove cached file \(file.url.lastPathComponent): \(error.localizedDescription)")
                #endif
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
                    let preview = Self.makePDFPreviewImage(from: data)
                    await MainActor.run {
                        self.image = preview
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
