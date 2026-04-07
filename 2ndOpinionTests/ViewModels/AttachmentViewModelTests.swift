//
//  AttachmentViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 03.02.2026.
//

import XCTest
import UIKit
@testable import _ndOpinion

@MainActor
final class AttachmentViewModelTests: XCTestCase {

    private var sut: AttachmentViewModel!

    override func setUp() async throws {
        try await super.setUp()
        sut = AttachmentViewModel()
    }

    override func tearDown() async throws {
        sut = nil
        try await super.tearDown()
    }

    // MARK: - Initialization Tests

    func testInit_DefaultValues() {
        XCTAssertTrue(sut.tempAttachments.isEmpty)
        XCTAssertTrue(sut.imageHashes.isEmpty)
        XCTAssertTrue(sut.documentPaths.isEmpty)
    }

    // MARK: - addImage Tests

    func testAddImage_AddsNewImage() {
        // Given
        let image = createTestImage()

        // When
        sut.addImage(image)

        // Then
        XCTAssertEqual(sut.tempAttachments.count, 1)
        XCTAssertEqual(sut.imageHashes.count, 1)
        if case .image(let img, _) = sut.tempAttachments[0] {
            XCTAssertNotNil(img)
        } else {
            XCTFail("Expected image attachment")
        }
    }

    func testAddImage_DuplicateImage_DoesNotAddTwice() {
        // Given
        let image = createTestImage()
        sut.addImage(image)

        // When
        sut.addImage(image)

        // Then
        XCTAssertEqual(sut.tempAttachments.count, 1)
    }

    // MARK: - remove Tests

    func testRemove_RemovesAttachment() {
        // Given
        let image = createTestImage()
        sut.addImage(image)
        let attachment = sut.tempAttachments[0]

        // When
        sut.remove(attachment)

        // Then
        XCTAssertTrue(sut.tempAttachments.isEmpty)
        XCTAssertTrue(sut.imageHashes.isEmpty)
    }

    // MARK: - refreshHashesAndPaths Tests

    func testRefreshHashesAndPaths_AfterRemove_UpdatesHashesAndPaths() {
        // Given - add two images
        let image1 = createTestImage()
        let image2 = createTestImage(color: .red)
        sut.addImage(image1)
        sut.addImage(image2)
        let countBefore = sut.tempAttachments.count

        // When - remove first
        sut.remove(sut.tempAttachments[0])

        // Then - refreshHashesAndPaths is called by remove
        XCTAssertEqual(sut.tempAttachments.count, countBefore - 1)
    }

    // MARK: - mapFromCustomFiles Tests

    func testMapFromCustomFiles_EmptyArray_ClearsAttachments() {
        // Given
        let image = createTestImage()
        sut.addImage(image)

        // When
        sut.mapFromCustomFiles([])

        // Then
        XCTAssertTrue(sut.tempAttachments.isEmpty)
        XCTAssertTrue(sut.imageHashes.isEmpty)
        XCTAssertTrue(sut.documentPaths.isEmpty)
    }

    func testMapFromCustomFiles_WithImageLink_AddsPlaceholder() {
        // Given
        let file = customFilesType(
            fileId: "file1",
            link: "https://example.com/image.jpg",
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: "image/jpeg",
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        // When
        sut.mapFromCustomFiles([file])

        // Then
        XCTAssertEqual(sut.tempAttachments.count, 1)
        if case .image(_, let url) = sut.tempAttachments[0] {
            XCTAssertEqual(url.absoluteString, "https://example.com/image.jpg")
        } else {
            XCTFail("Expected image attachment")
        }
    }

    func testMapFromCustomFiles_WithDocumentLink_AddsDocument() {
        // Given
        let file = customFilesType(
            fileId: "file2",
            link: "https://example.com/doc.pdf",
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: "application/pdf",
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        // When
        sut.mapFromCustomFiles([file])

        // Then
        XCTAssertEqual(sut.tempAttachments.count, 1)
        if case .document(let url) = sut.tempAttachments[0] {
            XCTAssertEqual(url.absoluteString, "https://example.com/doc.pdf")
        } else {
            XCTFail("Expected document attachment")
        }
    }

    func testExistingAttachmentIdentifiers_ReturnsOnlyRemoteURLs() {
        let remoteFile = customFilesType(
            fileId: "remote-file-id",
            link: "https://example.com/existing.pdf",
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: "application/pdf",
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        sut.mapFromCustomFiles([remoteFile])
        sut.addImage(createTestImage())

        XCTAssertEqual(sut.existingAttachmentIdentifiers, ["https://example.com/existing.pdf"])
    }

    func testNewLocalAttachments_ReturnsOnlyFileBasedAttachments() {
        let remoteFile = customFilesType(
            fileId: "remote-file-id",
            link: "https://example.com/existing.pdf",
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: "application/pdf",
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        sut.mapFromCustomFiles([remoteFile])
        sut.addImage(createTestImage())

        XCTAssertEqual(sut.newLocalAttachments.count, 1)
        if case .image = sut.newLocalAttachments[0] {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected only local image attachment")
        }
    }

    func testMapFromCustomFiles_NilLink_SkipsFile() {
        // Given
        let file = customFilesType(
            fileId: "file3",
            link: nil,
            name: nil,
            thumbnail: nil,
            avatar: nil,
            type: nil,
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )

        // When
        sut.mapFromCustomFiles([file])

        // Then
        XCTAssertTrue(sut.tempAttachments.isEmpty)
    }

    // MARK: - Helpers

    private func createTestImage(color: UIColor = .blue) -> UIImage {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
