//
//  MediaImagePipelineTests.swift
//  2ndOpinionTests
//

import XCTest
import UIKit
@testable import _ndOpinion

final class MediaImagePipelineTests: XCTestCase {
    private var temporaryCacheDirectory: URL!

    override func setUp() {
        super.setUp()
        temporaryCacheDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("MediaImagePipelineTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: temporaryCacheDirectory, withIntermediateDirectories: true)
        MediaCacheStore.testingCacheDirectoryURL = temporaryCacheDirectory
    }

    override func tearDown() async throws {
        await MediaImagePipeline.shared.clearAllCaches()
        MediaCacheStore.testingCacheDirectoryURL = nil
        try? FileManager.default.removeItem(at: temporaryCacheDirectory)
    }

    func testThumbnail_loadsImageFromDiskCache() async {
        let fileUrl = "https://cdn.example.com/public/records/thumb.png"
        guard let cacheKey = MediaCacheStore.cacheIdentifier(for: fileUrl) else {
            XCTFail("Missing cache key")
            return
        }

        let image = UIGraphicsImageRenderer(size: CGSize(width: 12, height: 12)).image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 12, height: 12))
        }
        guard let data = image.pngData() else {
            XCTFail("Failed to encode PNG")
            return
        }

        MediaCacheStore.saveData(data, cacheKey: cacheKey)
        await MediaImagePipeline.shared.clearMemoryCache()

        let thumbnail = await MediaImagePipeline.shared.thumbnail(for: .listThumbnail(fileUrl: fileUrl))

        XCTAssertNotNil(thumbnail)
    }

    func testClearAllCaches_clearsDiskAndMemory() async {
        let fileUrl = "https://cdn.example.com/public/records/cached.png"
        guard let cacheKey = MediaCacheStore.cacheIdentifier(for: fileUrl) else {
            XCTFail("Missing cache key")
            return
        }

        let image = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { _ in }
        MediaCacheStore.saveData(image.pngData() ?? Data(), cacheKey: cacheKey)

        _ = await MediaImagePipeline.shared.thumbnail(for: .listThumbnail(fileUrl: fileUrl))
        await MediaImagePipeline.shared.clearAllCaches()

        XCTAssertNil(MediaCacheStore.loadData(cacheKey: cacheKey))
        await MediaImagePipeline.shared.clearMemoryCache()
        let secondLoad = await MediaImagePipeline.shared.thumbnail(for: .listThumbnail(fileUrl: fileUrl))
        XCTAssertNil(secondLoad)
    }

    func testThumbnail_servesFromMemoryWhenDiskIsCleared() async {
        let fileUrl = "https://cdn.example.com/public/records/memory-only.png"
        guard let cacheKey = MediaCacheStore.cacheIdentifier(for: fileUrl) else {
            XCTFail("Missing cache key")
            return
        }

        let image = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 10)).image { context in
            UIColor.systemOrange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        }
        MediaCacheStore.saveData(image.pngData() ?? Data(), cacheKey: cacheKey)
        await MediaImagePipeline.shared.clearMemoryCache()

        let first = await MediaImagePipeline.shared.thumbnail(for: .listThumbnail(fileUrl: fileUrl))
        MediaCacheStore.clearDiskCache()
        let fromMemory = await MediaImagePipeline.shared.thumbnail(for: .listThumbnail(fileUrl: fileUrl))

        XCTAssertNotNil(first)
        XCTAssertNotNil(fromMemory)
    }
}
