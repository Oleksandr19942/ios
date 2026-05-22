//
//  MediaCacheStoreTests.swift
//  2ndOpinionTests
//

import XCTest
import UIKit
@testable import _ndOpinion

final class MediaCacheStoreTests: XCTestCase {
    private var temporaryCacheDirectory: URL!

    override func setUp() {
        super.setUp()
        temporaryCacheDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("MediaCacheStoreTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: temporaryCacheDirectory, withIntermediateDirectories: true)
        MediaCacheStore.testingCacheDirectoryURL = temporaryCacheDirectory
    }

    override func tearDown() {
        MediaCacheStore.testingCacheDirectoryURL = nil
        try? FileManager.default.removeItem(at: temporaryCacheDirectory)
        super.tearDown()
    }

    func testCacheIdentifier_prefersStoragePath() {
        let url = "https://bucket.s3.amazonaws.com/public/user/records/scan.jpg"

        let identifier = MediaCacheStore.cacheIdentifier(for: url)

        XCTAssertEqual(identifier, "public/user/records/scan.jpg")
    }

    func testExtractFileKey_stripsPublicPrefix() {
        let key = MediaCacheStore.extractFileKey(from: "https://bucket.s3.amazonaws.com/public/a/b.png")

        XCTAssertEqual(key, "a/b.png")
    }

    func testSaveAndLoad_roundTrip() {
        let cacheKey = "test-key"
        let payload = Data("cached-payload".utf8)

        MediaCacheStore.saveData(payload, cacheKey: cacheKey)
        let loaded = MediaCacheStore.loadData(cacheKey: cacheKey)

        XCTAssertEqual(loaded, payload)
    }

    func testClearDiskCache_removesStoredFiles() {
        let cacheKey = "clear-me"
        MediaCacheStore.saveData(Data([0x01, 0x02]), cacheKey: cacheKey)

        MediaCacheStore.clearDiskCache()

        XCTAssertNil(MediaCacheStore.loadData(cacheKey: cacheKey))
    }

    func testDecodedThumbnail_returnsImageForPNGData() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        guard let data = image.pngData() else {
            XCTFail("Failed to encode test PNG")
            return
        }

        let thumbnail = MediaCacheStore.decodedThumbnail(from: data, maxPixelSize: 72)

        XCTAssertNotNil(thumbnail)
    }
}
