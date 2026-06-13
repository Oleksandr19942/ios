//
//  MediaCacheStore.swift
//  2ndOpinion
//

import CryptoKit
import ImageIO
import PDFKit
import UIKit

/// Disk cache, URL keys, and image decoding shared by `MediaImagePipeline` and `MediaLoaderViewModel`.
enum MediaCacheStore {
    static let cacheFolderName = "S3MediaCache"
    static let maxCacheableFileSize = 20 * 1024 * 1024
    static let maxTotalDiskCacheSize = 200 * 1024 * 1024

    /// Overrides disk location in unit tests.
    static var testingCacheDirectoryURL: URL?

    // MARK: - Cache keys

    static func cacheIdentifier(for fileUrl: String) -> String? {
        let key = extractStoragePath(from: fileUrl) ?? extractFileKey(from: fileUrl)
        return key.isEmpty ? nil : key
    }

    static func extractFileKey(from url: String) -> String {
        let components = url.split(separator: "/")
        if let startIndex = components.firstIndex(where: { $0.contains("amazonaws.com") }) {
            let key = components[(startIndex + 1)...].joined(separator: "/")
            return key.replacingOccurrences(of: "public/", with: "")
        }
        return url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    static func extractStoragePath(from url: String) -> String? {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if S3StorageFileReference.isStorageKey(trimmed) {
            return trimmed
        }

        guard let parsedURL = URL(string: trimmed) else { return nil }
        let path = parsedURL.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return path.isEmpty ? nil : path
    }

    // MARK: - Disk

    static func loadData(cacheKey: String) -> Data? {
        guard let cacheURL = fileURL(cacheKey: cacheKey) else { return nil }
        let data = try? Data(contentsOf: cacheURL, options: [.mappedIfSafe])
        if data != nil {
            try? FileManager.default.setAttributes(
                [.modificationDate: Date()],
                ofItemAtPath: cacheURL.path
            )
        }
        return data
    }

    static func saveData(_ data: Data, cacheKey: String) {
        guard data.count <= maxCacheableFileSize else { return }
        guard let cacheURL = fileURL(cacheKey: cacheKey) else { return }

        do {
            let directory = cacheURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
            try data.write(to: cacheURL, options: .atomic)
            trimDiskCacheIfNeeded()
        } catch {
            #if DEBUG
            print("⚠️ Failed to cache media data: \(error.localizedDescription)")
            #endif
        }
    }

    static func clearDiskCache() {
        guard let directory = cacheDirectoryURL() else { return }
        try? FileManager.default.removeItem(at: directory)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
    }

    // MARK: - Decoding

    static func decodedThumbnail(from data: Data, maxPixelSize: CGFloat) -> UIImage? {
        if PDFDocument(data: data) != nil {
            return pdfThumbnail(from: data, maxPixelSize: maxPixelSize)
        }
        return downsampledImage(from: data, maxPixelSize: maxPixelSize) ?? UIImage(data: data)
    }

    static func downsampledImage(from data: Data, maxPixelSize: CGFloat) -> UIImage? {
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

    static func pdfThumbnail(from data: Data, maxPixelSize: CGFloat) -> UIImage? {
        guard let pdfDocument = PDFDocument(data: data), let page = pdfDocument.page(at: 0) else {
            return nil
        }
        let side = max(maxPixelSize, 1)
        return page.thumbnail(of: CGSize(width: side, height: side), for: .mediaBox)
    }

    static func pdfPreviewImage(from data: Data, maxSide: CGFloat = 1024) -> UIImage? {
        pdfThumbnail(from: data, maxPixelSize: maxSide)
    }

    // MARK: - Private

    private static func cacheDirectoryURL() -> URL? {
        if let testingCacheDirectoryURL {
            return testingCacheDirectoryURL
        }
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(cacheFolderName, isDirectory: true)
    }

    private static func fileURL(cacheKey: String) -> URL? {
        guard !cacheKey.isEmpty, let cacheDirectory = cacheDirectoryURL() else { return nil }
        let digest = SHA256.hash(data: Data(cacheKey.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        return cacheDirectory.appendingPathComponent(digest)
    }

    private static func trimDiskCacheIfNeeded() {
        guard let cacheDirectory = cacheDirectoryURL() else { return }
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

        guard totalSize > maxTotalDiskCacheSize else { return }

        let sortedByAge = files.sorted { $0.modifiedAt < $1.modifiedAt }
        var bytesToFree = totalSize - maxTotalDiskCacheSize

        for file in sortedByAge where bytesToFree > 0 {
            if let _ = try? FileManager.default.removeItem(at: file.url) {
                bytesToFree -= file.size
            }
        }
    }
}
