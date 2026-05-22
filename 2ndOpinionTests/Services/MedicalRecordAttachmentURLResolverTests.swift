//
//  MedicalRecordAttachmentURLResolverTests.swift
//  2ndOpinionTests
//

import Amplify
import XCTest
@testable import _ndOpinion

final class MedicalRecordAttachmentURLResolverTests: XCTestCase {
    func testImageUrl_prefersAvatarOverThumbnail() {
        let record = makeRecord(
            attachments: [
                makeAttachment(
                    avatar: "https://cdn.example.com/avatar.jpg",
                    thumbnail: "https://cdn.example.com/thumb.jpg"
                )
            ]
        )

        XCTAssertEqual(
            MedicalRecordAttachmentURLResolver.imageUrl(for: record),
            "https://cdn.example.com/avatar.jpg"
        )
    }

    func testImageUrl_usesThumbnailWhenAvatarMissing() {
        let record = makeRecord(
            attachments: [
                makeAttachment(
                    avatar: nil,
                    thumbnail: "https://cdn.example.com/thumb.png"
                )
            ]
        )

        XCTAssertEqual(
            MedicalRecordAttachmentURLResolver.imageUrl(for: record),
            "https://cdn.example.com/thumb.png"
        )
    }

    func testImageUrl_usesImageLinkWhenAvatarAndThumbnailMissing() {
        let record = makeRecord(
            attachments: [
                makeAttachment(
                    avatar: nil,
                    thumbnail: nil,
                    link: "https://cdn.example.com/scan.jpeg"
                )
            ]
        )

        XCTAssertEqual(
            MedicalRecordAttachmentURLResolver.imageUrl(for: record),
            "https://cdn.example.com/scan.jpeg"
        )
    }

    func testImageUrl_usesImageFileIdAsFallback() {
        let record = makeRecord(
            attachments: [
                makeAttachment(
                    avatar: nil,
                    thumbnail: nil,
                    link: "https://cdn.example.com/report.pdf",
                    fileId: "public/user/photo.png"
                )
            ]
        )

        XCTAssertEqual(
            MedicalRecordAttachmentURLResolver.imageUrl(for: record),
            "public/user/photo.png"
        )
    }

    func testImageUrl_returnsNilWhenNoImageSources() {
        let record = makeRecord(
            attachments: [
                makeAttachment(
                    avatar: nil,
                    thumbnail: nil,
                    link: "https://cdn.example.com/report.pdf",
                    fileId: "public/user/report.pdf"
                )
            ]
        )

        XCTAssertNil(MedicalRecordAttachmentURLResolver.imageUrl(for: record))
    }

    func testImageUrl_returnsNilWhenAttachmentsEmpty() {
        XCTAssertNil(MedicalRecordAttachmentURLResolver.imageUrl(for: makeRecord(attachments: [])))
    }

    // MARK: - Helpers

    private func makeRecord(attachments: [customFilesType]) -> MedicalRecord {
        MedicalRecord(
            id: "record-\(UUID().uuidString)",
            userId: "user-id",
            title: "Title",
            attachments: attachments.map { Optional($0) },
            createdAt: Temporal.DateTime(Date()),
            owner: "owner-id"
        )
    }

    private func makeAttachment(
        avatar: String? = nil,
        thumbnail: String? = nil,
        link: String? = nil,
        fileId: String? = nil
    ) -> customFilesType {
        customFilesType(
            fileId: fileId,
            link: link,
            name: nil,
            thumbnail: thumbnail,
            avatar: avatar,
            type: nil,
            kind: nil,
            informationType: nil,
            structuredInformation: nil,
            description: nil
        )
    }
}
