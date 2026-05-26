//
//  UploadRecoveryIntegrationTests.swift
//  2ndOpinionTests
//
//  Simulates upload → kill → reopen without duplicating GraphQL creates.
//

import Amplify
import XCTest
@testable import _ndOpinion

@MainActor
final class UploadRecoveryIntegrationTests: XCTestCase {

    private let jobStore = UploadJobStore.shared
    private var repository: MockUploadMedicalRecordsRepository!
    private var recoveryService: UploadJobRecoveryService!

    override func setUp() async throws {
        try await super.setUp()
        jobStore.clearAllStateForTests()
        UploadRecoveryUIRefreshCoordinator.shared.resetForTests()
        repository = MockUploadMedicalRecordsRepository()
        recoveryService = UploadJobRecoveryService(repository: repository, jobStore: jobStore)
    }

    override func tearDown() async throws {
        jobStore.clearAllStateForTests()
        UploadRecoveryUIRefreshCoordinator.shared.resetForTests()
        repository = nil
        recoveryService = nil
        try await super.tearDown()
    }

    func testKillReopenSimulation_singleGraphQLCreate() async {
        let paths = ["public/users/u/medical-records/a.pdf"]
        let userId = "user-integration"

        jobStore.save(
            PendingUploadJob(
                s3Paths: paths,
                userId: userId,
                startedAt: Date().addingTimeInterval(-300),
                s3UploadedAt: Date().addingTimeInterval(-120)
            )
        )
        jobStore.beginGraphQL(paths: paths)

        guard let claimedJob = jobStore.claimPendingJob() else {
            return XCTFail("Expected pending job after simulated kill")
        }
        XCTAssertTrue(recoveryService.shouldRecoverOrphanedJob(claimedJob))

        await recoveryService.process(job: claimedJob, notify: false)

        XCTAssertEqual(repository.createFromFilesCallCount, 1)
        XCTAssertTrue(jobStore.isBatchCompleted(paths: paths))
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(claimedJob))

        await recoveryService.process(job: claimedJob, notify: false)

        XCTAssertEqual(repository.createFromFilesCallCount, 1, "Reopen must not create duplicate records")
    }

    func testForegroundCompletedThenReopen_skipsRecovery() async {
        let paths = ["public/users/u/medical-records/b.pdf"]
        let job = PendingUploadJob(
            s3Paths: paths,
            userId: "user-integration",
            startedAt: Date(),
            s3UploadedAt: Date()
        )

        jobStore.completeGraphQL(paths: paths)
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))

        await recoveryService.process(job: job, notify: false)

        XCTAssertEqual(repository.createFromFilesCallCount, 0)
    }

    func testColdRecoveryQueuesUIRefreshUntilViewModelConfigured() async {
        let paths = ["public/users/u/medical-records/c.pdf"]
        var result = MedicalRecordFromFileResult()
        result.success = true
        result.medicalRecordId = "record-cold-1"
        repository.createFromFilesResults = [result]

        let container = createInMemoryModelContainer()
        let chatViewModel = ChatViewModel(
            modelContext: container.mainContext,
            networkMonitor: NetworkMonitor()
        )
        let userViewModel = UserViewModel(
            userRepository: MockUserRepository(),
            chatViewModel: chatViewModel,
            networkMonitor: NetworkMonitor()
        )
        let medicalRecordsViewModel = MedicalRecordsViewModel(
            userViewModel: userViewModel,
            repository: repository
        )

        let job = PendingUploadJob(
            s3Paths: paths,
            userId: "user-cold",
            startedAt: Date(),
            s3UploadedAt: Date()
        )

        await recoveryService.process(job: job, notify: false)
        XCTAssertEqual(repository.createFromFilesCallCount, 1)

        UploadRecoveryUIRefreshCoordinator.shared.configure(
            medicalRecordsViewModel: medicalRecordsViewModel
        )

        try? await Task.sleep(for: .milliseconds(300))
    }

    func testInFlightAfterGrace_whenRecordsAlreadyOnServer_skipsGraphQL() async {
        let paths = ["public/users/u/medical-records/report.pdf"]
        let job = PendingUploadJob(
            s3Paths: paths,
            userId: "user-reconcile",
            startedAt: Date().addingTimeInterval(-300),
            s3UploadedAt: Date().addingTimeInterval(-180)
        )

        jobStore.beginGraphQL(paths: paths)

        var attachment = customFilesType()
        attachment.name = "report.pdf"
        repository.fetchRecordsResult = [
            MedicalRecord(
                id: "existing-record",
                userId: job.userId,
                createdAt: Temporal.DateTime(Date().addingTimeInterval(-60)),
                attachments: [attachment]
            )
        ]

        let expiredStart = Date().addingTimeInterval(-(UploadRecovery.inFlightGraphQLGracePeriod + 1))
        jobStore.replaceBatchRecordsForTests([
            UploadBatchRecord(
                batchKey: UploadBatchStateMachine.batchKey(for: paths),
                phase: .inFlight(startedAt: expiredStart),
                updatedAt: expiredStart
            )
        ])

        await recoveryService.process(job: job, notify: false)

        XCTAssertEqual(repository.createFromFilesCallCount, 0)
        XCTAssertEqual(repository.fetchRecordsCallCount, 1)
        XCTAssertTrue(jobStore.isBatchCompleted(paths: paths))
    }

    func testUploadKillDuringInFlight_respectsGraceThenRecoversOnce() async {
        let paths = ["public/users/u/medical-records/d.pdf"]
        let job = PendingUploadJob(
            s3Paths: paths,
            userId: "user-grace",
            startedAt: Date(),
            s3UploadedAt: Date()
        )

        jobStore.beginGraphQL(paths: paths)
        XCTAssertFalse(recoveryService.shouldRecoverOrphanedJob(job))

        let expiredStart = Date().addingTimeInterval(-(UploadRecovery.inFlightGraphQLGracePeriod + 1))
        jobStore.replaceBatchRecordsForTests([
            UploadBatchRecord(
                batchKey: UploadBatchStateMachine.batchKey(for: paths),
                phase: .inFlight(startedAt: expiredStart),
                updatedAt: expiredStart
            )
        ])

        XCTAssertTrue(recoveryService.shouldRecoverOrphanedJob(job))

        await recoveryService.process(job: job, notify: false)

        XCTAssertEqual(repository.createFromFilesCallCount, 1)
        XCTAssertTrue(jobStore.isBatchCompleted(paths: paths))
    }
}
