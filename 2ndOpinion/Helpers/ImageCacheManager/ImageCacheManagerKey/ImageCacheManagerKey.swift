//
//  ImageCacheManagerKey.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.04.2025.
//

import SwiftUI

private struct ImageCacheManagerKey: EnvironmentKey {
    static let defaultValue: ImageCacheManager = ImageCacheManager()
}

extension EnvironmentValues {
    var imageCacheManager: ImageCacheManager {
        get { self[ImageCacheManagerKey.self] }
        set { self[ImageCacheManagerKey.self] = newValue }
    }
}
