//
//  FileUploadViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
@testable import _ndOpinion

@MainActor
final class FileUploadViewModelTests: XCTestCase {

    private var sut: FileUploadViewModel!

    override func setUp() async throws {
        try await super.setUp()
        sut = FileUploadViewModel()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertEqual(sut.ongoingUploads, 0)
        XCTAssertEqual(sut.uploadProgress, 0.0)
        XCTAssertNil(sut.uploadError)
        XCTAssertFalse(sut.uploadSuccess)
        XCTAssertTrue(sut.uploadedFileUrl.isEmpty)
        XCTAssertTrue(sut.uploadedOrder.isEmpty)
        XCTAssertFalse(sut.isUploading)
    }

    // MARK: - isUploading Tests

    func testIsUploading_WhenOngoingUploadsZero_ReturnsFalse() {
        XCTAssertFalse(sut.isUploading)
    }

    func testIsUploading_WhenOngoingUploadsPositive_ReturnsTrue() {
        sut.ongoingUploads = 1
        XCTAssertTrue(sut.isUploading)
    }
}
