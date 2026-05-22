//
//  MediaImagePipeline.swift
//  2ndOpinion
//

import UIKit

/// Shared image loading for list thumbnails: memory cache, deduplicated downloads, concurrency limit.
actor MediaImagePipeline {
    static let shared = MediaImagePipeline()

    private let memoryCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 120
        cache.totalCostLimit = 48 * 1024 * 1024
        return cache
    }()

    private var inFlight: [String: Task<UIImage?, Never>] = [:]
    private let downloadLimiter = AsyncSemaphore(value: 4)

    private static let didRegisterMemoryWarning: Void = {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { _ in
            Task { await MediaImagePipeline.shared.clearMemoryCache() }
        }
        return ()
    }()

    private init() {
        _ = Self.didRegisterMemoryWarning
    }

    /// Clears in-memory thumbnails and cancels in-flight downloads.
    func clearMemoryCache() {
        memoryCache.removeAllObjects()
        for task in inFlight.values {
            task.cancel()
        }
        inFlight.removeAll()
    }

    /// Clears memory and disk caches. Use on logout and account deletion.
    func clearAllCaches() {
        clearMemoryCache()
        MediaCacheStore.clearDiskCache()
    }

    func thumbnail(for request: MediaImageRequest) async -> UIImage? {
        await thumbnail(for: request.fileUrl, maxPixelSize: request.maxPixelSize)
    }

    func thumbnail(for fileUrl: String, maxPixelSize: CGFloat) async -> UIImage? {
        guard let cacheKey = MediaCacheStore.cacheIdentifier(for: fileUrl), !cacheKey.isEmpty else {
            return nil
        }

        if let cached = memoryCache.object(forKey: cacheKey as NSString) {
            return cached
        }

        if let existing = inFlight[cacheKey] {
            return await existing.value
        }

        let task = Task<UIImage?, Never> {
            await downloadLimiter.wait()
            defer { Task { await downloadLimiter.signal() } }

            if Task.isCancelled { return nil }

            if let diskData = MediaCacheStore.loadData(cacheKey: cacheKey),
               let image = MediaCacheStore.decodedThumbnail(from: diskData, maxPixelSize: maxPixelSize) {
                storeInMemory(image, key: cacheKey)
                return image
            }

            guard let data = await MediaRemoteDownloader.download(fileUrl: fileUrl) else {
                return nil
            }

            if Task.isCancelled { return nil }

            MediaCacheStore.saveData(data, cacheKey: cacheKey)

            guard let image = MediaCacheStore.decodedThumbnail(from: data, maxPixelSize: maxPixelSize) else {
                return nil
            }

            storeInMemory(image, key: cacheKey)
            return image
        }

        inFlight[cacheKey] = task
        defer { inFlight[cacheKey] = nil }
        return await task.value
    }

    /// Warms memory/disk cache for upcoming list rows without blocking UI.
    nonisolated func prefetch(_ requests: [MediaImageRequest], maxCount: Int = 12) {
        let batch = Array(requests.prefix(maxCount))
        guard !batch.isEmpty else { return }

        Task.detached(priority: .utility) {
            for request in batch {
                if Task.isCancelled { return }
                _ = await MediaImagePipeline.shared.thumbnail(for: request)
            }
        }
    }

    var inFlightCount: Int { inFlight.count }

    private func storeInMemory(_ image: UIImage, key: String) {
        let cost = image.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
        memoryCache.setObject(image, forKey: key as NSString, cost: cost)
    }
}

// MARK: - Concurrency limiter

private actor AsyncSemaphore {
    private var value: Int
    private var waiters: [CheckedContinuation<Void, Never>] = []

    init(value: Int) {
        self.value = value
    }

    func wait() async {
        if value > 0 {
            value -= 1
            return
        }
        await withCheckedContinuation { waiters.append($0) }
    }

    func signal() {
        if waiters.isEmpty {
            value += 1
        } else {
            waiters.removeFirst().resume()
        }
    }
}
