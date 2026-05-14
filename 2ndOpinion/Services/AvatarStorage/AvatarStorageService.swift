//
//  AvatarStorageService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 29.04.2026.
//

import UIKit
import Amplify

enum AvatarStorageService {
    private static let avatarSize = CGSize(width: 200, height: 200)
    private static let jpegQuality: CGFloat = 0.8

    // MARK: - Public API

    /// Uploads a UIImage to S3 and returns the storage path.
    static func upload(_ image: UIImage, userID: String) async throws -> String {
        let path = storagePath(for: userID)
        guard let data = image.resized(to: avatarSize)?.jpegData(compressionQuality: jpegQuality) else {
            throw StorageError.unknown("Failed to encode avatar image as JPEG", nil)
        }
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("avatar_\(userID).jpg")
        try data.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }
        _ = try await Amplify.Storage.uploadFile(path: .fromString(path), local: tempURL).value
        cacheLocally(data: data, userID: userID)
        return path
    }

    /// Loads an avatar image from an optional avatar string.
    /// - Handles S3 paths ("public/…") and legacy base64 strings.
    static func loadImage(from avatar: String?, userID: String? = nil) async -> UIImage? {
        guard let avatar else { return nil }
        return await loadImage(from: avatar, userID: userID)
    }

    /// Loads an avatar image from an avatar string.
    /// - Handles S3 paths ("public/…") and legacy base64 strings.
    static func loadImage(from avatar: String, userID: String? = nil) async -> UIImage? {
        if isStoragePath(avatar) {
            if let id = userID, let cached = loadFromLocalCache(userID: id) {
                return cached
            }
            return try? await download(path: avatar, userID: userID)
        }
        // Legacy: base64-encoded string
        return avatar.toImage()
    }

    /// Removes the avatar from S3 and clears the local cache.
    static func remove(userID: String) async {
        let path = storagePath(for: userID)
        _ = try? await Amplify.Storage.remove(path: .fromString(path))
        let url = localCacheURL(userID: userID)
        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Helpers

    static func isStoragePath(_ string: String) -> Bool {
        string.hasPrefix("public/")
    }

    static func storagePath(for userID: String) -> String {
        "public/users/\(userID)/avatar.jpg"
    }

    // MARK: - Private

    private static func download(path: String, userID: String?) async throws -> UIImage {
        let data = try await Amplify.Storage.downloadData(path: .fromString(path)).value
        guard let image = UIImage(data: data) else {
            throw StorageError.unknown("Invalid image data at path: \(path)", nil)
        }
        if let id = userID {
            cacheLocally(data: data, userID: id)
        }
        return image
    }

    private static func cacheLocally(data: Data, userID: String) {
        let url = localCacheURL(userID: userID)
        try? data.write(to: url, options: .atomic)
    }

    private static func loadFromLocalCache(userID: String) -> UIImage? {
        let url = localCacheURL(userID: userID)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private static func localCacheURL(userID: String) -> URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("avatar_\(userID).jpg")
    }
}
