//
//  UploadJobRecoveryService.swift
//  2ndOpinion
//

import FirebaseCrashlytics
import Foundation

struct UploadJobRecoveryService {
    private let repository: MedicalRecordsRepository

    init(repository: MedicalRecordsRepository = DefaultMedicalRecordsRepository()) {
        self.repository = repository
    }

    func shouldRecoverOrphanedJob(_ job: PendingUploadJob) -> Bool {
        if job.s3UploadedAt != nil {
            return !job.s3Paths.isEmpty
        }
        return Date().timeIntervalSince(job.startedAt) > UploadRecovery.orphanJobTimeout
            && !job.s3Paths.isEmpty
    }

    func process(job: PendingUploadJob, notify: Bool) async {
        UploadLocalNotificationService.cancelAll()

        guard !job.s3Paths.isEmpty else {
            if notify {
                UploadLocalNotificationService.schedule(result: .allFailed)
            }
            return
        }

        do {
            let results = try await repository.createMedicalRecordsFromFiles(
                files: job.s3Paths,
                userId: job.userId
            )

            guard notify else { return }

            UploadLocalNotificationService.schedule(
                result: UploadNotificationResult.fromCreateResults(results)
            )
        } catch {
            Crashlytics.crashlytics().record(error: error)
            if notify {
                UploadLocalNotificationService.schedule(result: .allFailed)
            }
        }
    }
}
