//
//  UploadJobRecoveryService.swift
//  2ndOpinion
//

import FirebaseCrashlytics
import Foundation

struct UploadJobRecoveryService {
    private let repository: MedicalRecordsRepository
    private let jobStore: UploadJobStore

    init(
        repository: MedicalRecordsRepository = DefaultMedicalRecordsRepository(),
        jobStore: UploadJobStore = .shared
    ) {
        self.repository = repository
        self.jobStore = jobStore
    }

    func recoveryDecision(
        for job: PendingUploadJob,
        now: Date = Date()
    ) -> UploadRecoveryDecision {
        let phase = jobStore.batchPhase(for: job.s3Paths)
        return UploadBatchStateMachine.recoveryDecision(job: job, phase: phase, now: now)
    }

    func shouldRecoverOrphanedJob(
        _ job: PendingUploadJob,
        now: Date = Date()
    ) -> Bool {
        recoveryDecision(for: job, now: now) == .recover
    }

    /// After in-flight grace, finalize the batch if the server already created records (no duplicate GraphQL).
    func scheduleInFlightReconciliation(for job: PendingUploadJob) {
        let jobStore = jobStore
        let repository = repository
        Task {
            await Self.runInFlightReconciliation(
                job: job,
                jobStore: jobStore,
                repository: repository
            )
        }
    }

    func process(job: PendingUploadJob, notify: Bool) async {
        UploadLocalNotificationService.cancelAll()

        guard !jobStore.isBatchCompleted(paths: job.s3Paths) else { return }

        if await reconcileAndFinalizeIfPossible(job: job) {
            return
        }

        guard !job.s3Paths.isEmpty else {
            if notify {
                UploadLocalNotificationService.schedule(result: .allFailed)
            }
            return
        }

        do {
            jobStore.beginGraphQL(paths: job.s3Paths)
            let results = try await repository.createMedicalRecordsFromFiles(
                files: job.s3Paths,
                userId: job.userId
            )
            jobStore.completeGraphQL(paths: job.s3Paths)
            jobStore.clear()

            let recordIds = Self.createdRecordIds(from: results)
            if !recordIds.isEmpty {
                await UploadRecoveryUIRefreshCoordinator.shared.refreshAfterRecovery(
                    recordIds: recordIds,
                    userId: job.userId
                )
            }

            if notify {
                UploadLocalNotificationService.schedule(
                    result: UploadNotificationResult.fromCreateResults(results)
                )
            } else {
                UploadLocalNotificationService.cancelAll()
            }
        } catch {
            jobStore.failGraphQL(paths: job.s3Paths)
            Crashlytics.crashlytics().record(error: error)
            if notify {
                UploadLocalNotificationService.schedule(result: .allFailed)
            }
        }
    }

    @discardableResult
    func reconcileAndFinalizeIfPossible(job: PendingUploadJob) async -> Bool {
        guard !job.s3Paths.isEmpty else { return false }
        guard !jobStore.isBatchCompleted(paths: job.s3Paths) else {
            jobStore.clear()
            return true
        }

        let records: [MedicalRecord]
        do {
            records = try await repository.fetchRecords(userId: job.userId)
        } catch {
            return false
        }

        guard let recordIds = UploadBatchReconciler.matchingRecordIds(for: job, in: records) else {
            return false
        }

        jobStore.completeGraphQL(paths: job.s3Paths)
        jobStore.clear()
        UploadLocalNotificationService.cancelAll()

        if !recordIds.isEmpty {
            await UploadRecoveryUIRefreshCoordinator.shared.refreshAfterRecovery(
                recordIds: recordIds,
                userId: job.userId
            )
        }
        return true
    }

    private static func runInFlightReconciliation(
        job: PendingUploadJob,
        jobStore: UploadJobStore,
        repository: MedicalRecordsRepository
    ) async {
        guard case .inFlight(let startedAt) = jobStore.batchPhase(for: job.s3Paths) else { return }

        let remaining = UploadRecovery.inFlightGraphQLGracePeriod - Date().timeIntervalSince(startedAt)
        if remaining > 0 {
            try? await Task.sleep(for: .seconds(remaining + 0.5))
        }

        guard !jobStore.isBatchCompleted(paths: job.s3Paths) else { return }

        let service = UploadJobRecoveryService(repository: repository, jobStore: jobStore)
        _ = await service.reconcileAndFinalizeIfPossible(job: job)
    }

    private static func createdRecordIds(from results: [MedicalRecordFromFileResult]) -> [String] {
        results.compactMap { result in
            guard result.success == true, let id = result.medicalRecordId, !id.isEmpty else {
                return nil
            }
            return id
        }
    }
}
