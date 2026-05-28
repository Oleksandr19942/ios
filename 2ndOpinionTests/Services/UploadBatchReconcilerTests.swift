//
//  UploadBatchReconcilerTests.swift
//  2ndOpinionTests
//

import Amplify
import XCTest
@testable import _ndOpinion

final class UploadBatchReconcilerTests: XCTestCase {

    func testMatchingRecordIds_whenAllFilesExist_returnsIds() {
        let path = "public/users/u/medical-records/report.pdf"
        let job = PendingUploadJob(
            s3Paths: [path],
            userId: "user-1",
            startedAt: Date().addingTimeInterval(-60),
            s3UploadedAt: Date()
        )

        var attachment = customFilesType()
        attachment.name = "report.pdf"

        let record = MedicalRecord(
            id: "record-1",
            userId: "user-1",
            attachments: [attachment],
            createdAt: Temporal.DateTime(Date().addingTimeInterval(-60))
        )

        let ids = UploadBatchReconciler.matchingRecordIds(for: job, in: [record])

        XCTAssertEqual(ids, ["record-1"])
    }

    func testMatchingRecordIds_whenFileMissing_returnsNil() {
        let job = PendingUploadJob(
            s3Paths: ["public/users/u/medical-records/missing.pdf"],
            userId: "user-1",
            startedAt: Date(),
            s3UploadedAt: Date()
        )

        var attachment = customFilesType()
        attachment.name = "other.pdf"

        let record = MedicalRecord(
            id: "record-1",
            userId: "user-1",
            attachments: [attachment],
            createdAt: Temporal.DateTime(Date())
        )

        XCTAssertNil(UploadBatchReconciler.matchingRecordIds(for: job, in: [record]))
    }
}
