//
//  ExtensionFileDataModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.04.2025.
//

import Amplify
import UIKit

extension FileDataModel {
    func loadAvatarImage(cacheManager: ImageCacheManager) async throws -> UIImage? {
        guard let url = self.avatar else {
            print("Avatar URL відсутній")
            return nil
        }
        if cacheManager.imageExists(for: url) {
            return cacheManager.getImage(for: url)
        } else {
            return try await cacheManager.downloadAndSaveImage(from: url)
        }
    }
    
    func loadPathImage(cacheManager: ImageCacheManager) async throws -> UIImage? {
        guard let url = self.path else {
            print("Path URL відсутній")
            return nil
        }
        if cacheManager.imageExists(for: url) {
            return cacheManager.getImage(for: url)
        } else {
            return try await cacheManager.downloadAndSaveImage(from: url)
        }
    }

    func loadThumbnailImage(cacheManager: ImageCacheManager) async throws -> UIImage? {
        guard let url = self.thumbnail else {
            print("Thumbnail URL відсутній")
            return nil
        }
        if cacheManager.imageExists(for: url) {
            return cacheManager.getImage(for: url)
        } else {
            return try await cacheManager.downloadAndSaveImage(from: url)
        }
    }
}
