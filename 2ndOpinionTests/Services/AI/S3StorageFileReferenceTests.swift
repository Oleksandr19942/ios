import XCTest
@testable import _ndOpinion

final class S3StorageFileReferenceTests: XCTestCase {
    private let storageKey = "public/users/user-1/chats/chat-1/files/photo.jpg"

    func testIsStorageKey_ReturnsTrueForPublicKey() {
        XCTAssertTrue(S3StorageFileReference.isStorageKey(storageKey))
    }

    func testIsStorageKey_ReturnsFalseForHTTPSURL() {
        XCTAssertFalse(
            S3StorageFileReference.isStorageKey("https://bucket.s3.amazonaws.com/public/users/user-1/files/photo.jpg")
        )
    }

    func testStorageKey_ReturnsSameKeyWhenAlreadyNormalized() {
        XCTAssertEqual(S3StorageFileReference.storageKey(from: storageKey), storageKey)
    }

    func testStorageKey_ExtractsKeyFromPresignedURL() {
        let presigned = "https://bucket.s3.eu-central-1.amazonaws.com/\(storageKey)?X-Amz-Algorithm=AWS4-HMAC-SHA256"

        XCTAssertEqual(S3StorageFileReference.storageKey(from: presigned), storageKey)
    }

    func testStorageKeys_DeduplicatesMixedReferences() {
        let presigned = "https://bucket.s3.eu-central-1.amazonaws.com/\(storageKey)?X-Amz-Signature=abc"

        let keys = S3StorageFileReference.storageKeys(from: [storageKey, presigned, storageKey])

        XCTAssertEqual(keys, [storageKey])
    }

    func testFileName_ReturnsLastPathComponent() {
        XCTAssertEqual(S3StorageFileReference.fileName(from: storageKey), "photo.jpg")
    }
}
