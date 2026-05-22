//
//  MediaRemoteDownloader.swift
//  2ndOpinion
//

import Amplify
import Foundation

/// Network / Amplify Storage downloads for media files.
enum MediaRemoteDownloader {
    static func download(fileUrl: String) async -> Data? {
        let directURL = URL(string: fileUrl)
        let storagePath = MediaCacheStore.extractStoragePath(from: fileUrl)
        let fileKey = MediaCacheStore.extractFileKey(from: fileUrl)
        return await download(
            directURL: directURL,
            storagePath: storagePath,
            fileKey: fileKey.isEmpty ? nil : fileKey
        )
    }

    static func download(
        directURL: URL?,
        storagePath: String?,
        fileKey: String?
    ) async -> Data? {
        if let directURL,
           let scheme = directURL.scheme?.lowercased(),
           scheme == "http" || scheme == "https",
           let (data, response) = try? await URLSession.shared.data(from: directURL),
           let statusCode = (response as? HTTPURLResponse)?.statusCode,
           (200...299).contains(statusCode) {
            return data
        }

        if let storagePath, !storagePath.isEmpty,
           let data = try? await Amplify.Storage.downloadData(path: .fromString(storagePath)).value {
            return data
        }

        let options = StorageDownloadDataRequest.Options(accessLevel: .guest)
        for key in storageKeyCandidates(for: fileKey) {
            if let data = try? await Amplify.Storage.downloadData(key: key, options: options).value {
                return data
            }
        }

        return nil
    }

    private static func storageKeyCandidates(for fileKey: String?) -> [String] {
        guard let fileKey, !fileKey.isEmpty else { return [] }
        if fileKey.hasPrefix("public/") {
            return [fileKey]
        }
        return [fileKey, "public/\(fileKey)"]
    }
}
