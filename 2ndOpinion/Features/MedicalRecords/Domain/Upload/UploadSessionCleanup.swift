//
//  UploadSessionCleanup.swift
//  2ndOpinion
//
//  Cancels stale upload notifications and finalizes batches when the app launches.
//

import Foundation

enum UploadSessionCleanup {
    /// Run before orphan recovery on cold start.
    static func onAppLaunch(
        jobStore: UploadJobStore = .shared,
        recovery: UploadJobRecoveryService = UploadJobRecoveryService()
    ) async {
        guard let job = jobStore.loadPendingJob() else {
            UploadLocalNotificationService.cancelAll()
            return
        }

        if jobStore.isBatchCompleted(paths: job.s3Paths) {
            jobStore.clear()
            UploadLocalNotificationService.cancelAll()
            return
        }

        _ = await recovery.reconcileAndFinalizeIfPossible(job: job)
    }
}
