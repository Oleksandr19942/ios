//
//  UploadRecoveryTests.swift
//  2ndOpinionTests
//

import XCTest
@testable import _ndOpinion

final class UploadRecoveryTests: XCTestCase {

    private let recoveryService = UploadJobRecoveryService(repository: DefaultMedicalRecordsRepository())

    override func setUp() {
        super.setUp()
        UploadJobStore.shared.clear()
    }

    override func tearDown() {
        UploadJobStore.shared.clear()
        super.tearDown()
    }

    func testMarkS3PhaseCompleted_withSuccessfulPaths_setsUploadedAt() {
        UploadJobStore.shared.save(makeJob(s3Paths: []))

        UploadJobStore.shared.markS3PhaseCompleted(successfulPaths: ["public/users/u/file.pdf"])

        let job = UploadJobStore.shared.loadPendingJob()
        XCTAssertEqual(job?.s3Paths, ["public/users/u/file.pdf"])
        XCTAssertNotNil(job?.s3UploadedAt)
    }

    func testMarkS3PhaseCompleted_withEmptyPaths_clearsUploadedAt() {
        UploadJobStore.shared.save(
            makeJob(s3Paths: ["stale"], s3UploadedAt: Date())
        )

        UploadJobStore.shared.markS3PhaseCompleted(successfulPaths: [])

        let job = UploadJobStore.shared.loadPendingJob()
        XCTAssertEqual(job?.s3Paths, [])
        XCTAssertNil(job?.s3UploadedAt)
    }

    func testAppendUploadedPath_accumulatesUniquePaths() {
        UploadJobStore.shared.save(makeJob(s3Paths: []))

        UploadJobStore.shared.appendUploadedPath("path-a")
        UploadJobStore.shared.appendUploadedPath("path-a")
        UploadJobStore.shared.appendUploadedPath("path-b")

        XCTAssertEqual(UploadJobStore.shared.loadPendingJob()?.s3Paths, ["path-a", "path-b"])
    }

    func testShouldRecoverOrphanedJob_whenS3PhaseCompletedWithPaths_returnsTrue() {
        let job = makeJob(s3Paths: ["path"], s3UploadedAt: Date())
        XCTAssertTrue(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenS3PhaseCompletedWithoutPaths_returnsFalse() {
        let job = makeJob(s3Paths: [], s3UploadedAt: Date())
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenTimedOutWithPaths_returnsTrue() {
        let job = makeJob(
            s3Paths: ["path"],
            startedAt: Date().addingTimeInterval(-(UploadRecovery.orphanJobTimeout + 1))
        )
        XCTAssertTrue(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenRecentWithoutUploadedAt_returnsFalse() {
        let job = makeJob(s3Paths: ["path"], startedAt: Date())
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenTimedOutWithoutPaths_returnsFalse() {
        let job = makeJob(
            s3Paths: [],
            startedAt: Date().addingTimeInterval(-(UploadRecovery.orphanJobTimeout + 1))
        )
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testFromCreateResults_allSucceeded() {
        let results = [
            makeFileResult(success: true),
            makeFileResult(success: true)
        ]
        XCTAssertEqual(UploadNotificationResult.fromCreateResults(results), .allSucceeded)
    }

    func testFromCreateResults_partial() {
        let results = [
            makeFileResult(success: true),
            makeFileResult(success: false)
        ]
        XCTAssertEqual(UploadNotificationResult.fromCreateResults(results), .partial)
    }

    func testFromCreateResults_allFailed() {
        let results = [
            makeFileResult(success: false),
            makeFileResult(success: false)
        ]
        XCTAssertEqual(UploadNotificationResult.fromCreateResults(results), .allFailed)
    }

    func testFromCreateResults_empty_returnsAllSucceeded() {
        XCTAssertEqual(UploadNotificationResult.fromCreateResults([]), .allSucceeded)
    }

    private func makeJob(
        s3Paths: [String],
        userId: String = "user-1",
        startedAt: Date = Date(),
        s3UploadedAt: Date? = nil
    ) -> PendingUploadJob {
        PendingUploadJob(
            s3Paths: s3Paths,
            userId: userId,
            startedAt: startedAt,
            s3UploadedAt: s3UploadedAt
        )
    }

    private func makeFileResult(success: Bool) -> MedicalRecordFromFileResult {
        var result = MedicalRecordFromFileResult()
        result.success = success
        return result
    }
}
