//
//  UploadRecoveryTests.swift
//  2ndOpinionTests
//

import XCTest
@testable import _ndOpinion

@MainActor
final class UploadRecoveryTests: XCTestCase {

    private let jobStore = UploadJobStore.shared
    private var recoveryService: UploadJobRecoveryService!

    override func setUp() {
        super.setUp()
        jobStore.clearAllStateForTests()
        UploadRecoveryUIRefreshCoordinator.shared.resetForTests()
        recoveryService = UploadJobRecoveryService(
            repository: DefaultMedicalRecordsRepository(),
            jobStore: jobStore
        )
    }

    override func tearDown() {
        jobStore.clearAllStateForTests()
        UploadRecoveryUIRefreshCoordinator.shared.resetForTests()
        super.tearDown()
    }

    // MARK: - Job store

    func testMarkS3PhaseCompleted_withSuccessfulPaths_setsUploadedAt() {
        jobStore.save(makeJob(s3Paths: []))

        jobStore.markS3PhaseCompleted(successfulPaths: ["public/users/u/file.pdf"])

        let job = jobStore.loadPendingJob()
        XCTAssertEqual(job?.s3Paths, ["public/users/u/file.pdf"])
        XCTAssertNotNil(job?.s3UploadedAt)
    }

    func testMarkS3PhaseCompleted_withEmptyPaths_clearsUploadedAt() {
        jobStore.save(
            makeJob(s3Paths: ["stale"], s3UploadedAt: Date())
        )

        jobStore.markS3PhaseCompleted(successfulPaths: [])

        let job = jobStore.loadPendingJob()
        XCTAssertEqual(job?.s3Paths, [])
        XCTAssertNil(job?.s3UploadedAt)
    }

    func testAppendUploadedPath_accumulatesUniquePaths() {
        jobStore.save(makeJob(s3Paths: []))

        jobStore.appendUploadedPath("path-a")
        jobStore.appendUploadedPath("path-a")
        jobStore.appendUploadedPath("path-b")

        XCTAssertEqual(jobStore.loadPendingJob()?.s3Paths, ["path-a", "path-b"])
    }

    // MARK: - State machine / recovery decision

    func testRecoveryDecision_whenBatchCompleted_skips() {
        let job = makeJob(s3Paths: ["path"], s3UploadedAt: Date())
        let decision = UploadBatchStateMachine.recoveryDecision(
            job: job,
            phase: .completed(at: Date())
        )
        XCTAssertEqual(decision, .skipAlreadyCompleted)
    }

    func testShouldRecoverOrphanedJob_whenS3PhaseCompletedWithPaths_returnsTrue() {
        let job = makeJob(s3Paths: ["path"], s3UploadedAt: Date())
        XCTAssertTrue(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenBatchAlreadyCompleted_returnsFalse() {
        let paths = ["path-a", "path-b"]
        jobStore.completeGraphQL(paths: paths)
        XCTAssertTrue(jobStore.isBatchCompleted(paths: paths))

        let job = makeJob(s3Paths: ["path-b", "path-a"], s3UploadedAt: Date())
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenGraphQLInFlightWithinGrace_returnsFalse() {
        let job = makeJob(s3Paths: ["path"], s3UploadedAt: Date())
        jobStore.save(job)
        jobStore.beginGraphQL(paths: ["path"])
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))
    }

    func testShouldRecoverOrphanedJob_whenGraphQLInFlightGraceExpired_returnsTrue() {
        let startedAt = Date().addingTimeInterval(-(UploadRecovery.inFlightGraphQLGracePeriod + 5))
        jobStore.replaceBatchRecordsForTests([
            UploadBatchRecord(
                batchKey: UploadBatchStateMachine.batchKey(for: ["path"]),
                phase: .inFlight(startedAt: startedAt),
                updatedAt: startedAt
            )
        ])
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

    func testCompleteGraphQL_marksBatchCompleted() {
        let paths = ["path-a", "path-b"]
        jobStore.completeGraphQL(paths: paths)
        XCTAssertTrue(jobStore.isBatchCompleted(paths: paths))
    }

    func testFailGraphQL_clearsInFlightState() {
        let paths = ["path"]
        jobStore.beginGraphQL(paths: paths)
        XCTAssertNotNil(jobStore.batchPhase(for: paths))

        jobStore.failGraphQL(paths: paths)
        XCTAssertNil(jobStore.batchPhase(for: paths))
    }

    // MARK: - Prune

    func testPrune_removesBatchesOlderThanTTL() {
        let expired = Date().addingTimeInterval(-(UploadRecovery.batchTTL + 60))
        let fresh = Date()
        let records = [
            UploadBatchRecord(batchKey: "old", phase: .completed(at: expired), updatedAt: expired),
            UploadBatchRecord(batchKey: "new", phase: .completed(at: fresh), updatedAt: fresh)
        ]

        let pruned = UploadBatchStateMachine.prune(records: records, now: Date())

        XCTAssertEqual(pruned.map(\.batchKey), ["new"])
    }

    func testPrune_keepsOnlyMaxStoredBatches() {
        let now = Date()
        let records = (0..<UploadRecovery.maxStoredBatches + 10).map { index in
            UploadBatchRecord(
                batchKey: "batch-\(index)",
                phase: .completed(at: now),
                updatedAt: now.addingTimeInterval(TimeInterval(-index))
            )
        }

        let pruned = UploadBatchStateMachine.prune(records: records, now: now)

        XCTAssertEqual(pruned.count, UploadRecovery.maxStoredBatches)
        XCTAssertEqual(pruned.first?.batchKey, "batch-0")
    }

    func testPersistBatchRecords_appliesPruneOnSave() {
        let now = Date()
        let records = (0..<UploadRecovery.maxStoredBatches + 3).map { index in
            UploadBatchRecord(
                batchKey: "batch-\(index)",
                phase: .completed(at: now),
                updatedAt: now.addingTimeInterval(TimeInterval(-index))
            )
        }
        jobStore.replaceBatchRecordsForTests(records)

        XCTAssertEqual(jobStore.allBatchRecordsForTests().count, UploadRecovery.maxStoredBatches)
        XCTAssertNil(
            jobStore.batchPhase(for: ["batch-\(UploadRecovery.maxStoredBatches + 2)"])
        )
        XCTAssertNotNil(jobStore.batchPhase(for: ["batch-0"]))
    }

    // MARK: - Notification mapping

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

    // MARK: - Helpers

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
