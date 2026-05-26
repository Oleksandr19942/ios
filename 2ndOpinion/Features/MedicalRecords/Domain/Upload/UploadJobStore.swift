//
//  UploadJobStore.swift
//  2ndOpinion
//
//  Persists a pending upload job so it can be recovered if the app is killed
//  mid-upload. When the OS wakes the app via handleEventsForBackgroundURLSession,
//  the background handler reads this store to call GraphQL and schedule a notification.
//
//  Note: `s3Paths` is populated via `appendUploadedPath` in the foreground upload loop.
//  If the app is killed before the first successful upload while Amplify finishes S3 in
//  a background URLSession, the store may stay empty until Amplify exposes completion callbacks.
//

import FirebaseCrashlytics
import Foundation

final class UploadJobStore {
    static let shared = UploadJobStore()

    private let defaults = UserDefaults.standard
    private let jobKey = "com.secondopinion.pendingUploadJob"
    private let batchRecordsKey = "com.secondopinion.uploadBatchRecords"
    private let legacyCompletedBatchesKey = "com.secondopinion.completedUploadBatches"
    private let legacyInFlightBatchesKey = "com.secondopinion.inFlightUploadBatches"
    private let lock = NSLock()

    func save(_ job: PendingUploadJob) {
        synchronized {
            persistJobUnlocked(job)
        }
    }

    func loadPendingJob() -> PendingUploadJob? {
        synchronized {
            loadPendingJobUnlocked()
        }
    }

    func appendUploadedPath(_ path: String) {
        synchronized {
            guard var job = loadPendingJobUnlocked() else { return }
            guard !job.s3Paths.contains(path) else { return }
            job.s3Paths.append(path)
            persistJobUnlocked(job)
        }
    }

    func markS3PhaseCompleted(successfulPaths: [String]) {
        synchronized {
            guard var job = loadPendingJobUnlocked() else { return }
            job.s3Paths = successfulPaths
            job.s3UploadedAt = successfulPaths.isEmpty ? nil : Date()
            persistJobUnlocked(job)
        }
    }

    func beginGraphQL(paths: [String]) {
        synchronized {
            guard !paths.isEmpty else { return }
            let now = Date()
            let records = UploadBatchStateMachine.upsertPhase(
                .inFlight(startedAt: now),
                for: paths,
                in: loadBatchRecordsUnlocked(),
                now: now
            )
            persistBatchRecordsUnlocked(records)
        }
    }

    func completeGraphQL(paths: [String]) {
        synchronized {
            guard !paths.isEmpty else { return }
            let now = Date()
            let records = UploadBatchStateMachine.upsertPhase(
                .completed(at: now),
                for: paths,
                in: loadBatchRecordsUnlocked(),
                now: now
            )
            persistBatchRecordsUnlocked(records)
        }
    }

    func failGraphQL(paths: [String]) {
        synchronized {
            guard !paths.isEmpty else { return }
            let records = UploadBatchStateMachine.removeBatch(
                for: paths,
                from: loadBatchRecordsUnlocked()
            )
            persistBatchRecordsUnlocked(records)
        }
    }

    func batchPhase(for paths: [String]) -> UploadBatchPhase? {
        synchronized {
            UploadBatchStateMachine.phase(for: paths, in: loadBatchRecordsUnlocked())
        }
    }

    func isBatchCompleted(paths: [String]) -> Bool {
        if case .completed = batchPhase(for: paths) {
            return true
        }
        return false
    }

    func clear() {
        synchronized {
            defaults.removeObject(forKey: jobKey)
        }
    }

    func clearAllStateForTests() {
        synchronized {
            defaults.removeObject(forKey: jobKey)
            defaults.removeObject(forKey: batchRecordsKey)
            defaults.removeObject(forKey: legacyCompletedBatchesKey)
            defaults.removeObject(forKey: legacyInFlightBatchesKey)
        }
    }

    func replaceBatchRecordsForTests(_ records: [UploadBatchRecord]) {
        synchronized {
            persistBatchRecordsUnlocked(records)
        }
    }

    func allBatchRecordsForTests() -> [UploadBatchRecord] {
        synchronized {
            loadBatchRecordsUnlocked()
        }
    }

    /// Loads and removes the pending job so only one recovery path can process it.
    func claimPendingJob() -> PendingUploadJob? {
        synchronized {
            guard let job = loadPendingJobUnlocked() else { return nil }
            defaults.removeObject(forKey: jobKey)
            return job
        }
    }

    // MARK: - Private

    private func synchronized<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private func loadPendingJobUnlocked() -> PendingUploadJob? {
        guard let data = defaults.data(forKey: jobKey) else { return nil }
        do {
            return try JSONDecoder().decode(PendingUploadJob.self, from: data)
        } catch {
            Crashlytics.crashlytics().record(error: error)
            defaults.removeObject(forKey: jobKey)
            return nil
        }
    }

    private func persistJobUnlocked(_ job: PendingUploadJob) {
        do {
            let data = try JSONEncoder().encode(job)
            defaults.set(data, forKey: jobKey)
        } catch {
            Crashlytics.crashlytics().record(error: error)
        }
    }

    private func loadBatchRecordsUnlocked() -> [UploadBatchRecord] {
        migrateLegacyBatchStateIfNeededUnlocked()

        guard let data = defaults.data(forKey: batchRecordsKey) else { return [] }
        do {
            return try JSONDecoder().decode([UploadBatchRecord].self, from: data)
        } catch {
            Crashlytics.crashlytics().record(error: error)
            defaults.removeObject(forKey: batchRecordsKey)
            return []
        }
    }

    private func persistBatchRecordsUnlocked(_ records: [UploadBatchRecord]) {
        let pruned = UploadBatchStateMachine.prune(records: records)
        do {
            let data = try JSONEncoder().encode(pruned)
            defaults.set(data, forKey: batchRecordsKey)
        } catch {
            Crashlytics.crashlytics().record(error: error)
        }
    }

    private func migrateLegacyBatchStateIfNeededUnlocked() {
        let hasNewStore = defaults.data(forKey: batchRecordsKey) != nil
        let legacyCompleted = defaults.stringArray(forKey: legacyCompletedBatchesKey)
        let legacyInFlight = defaults.stringArray(forKey: legacyInFlightBatchesKey)

        guard !hasNewStore, legacyCompleted != nil || legacyInFlight != nil else { return }

        let migrationDate = Date()
        var records: [UploadBatchRecord] = []

        for key in legacyCompleted ?? [] {
            records.append(
                UploadBatchRecord(
                    batchKey: key,
                    phase: .completed(at: migrationDate),
                    updatedAt: migrationDate
                )
            )
        }

        for key in legacyInFlight ?? [] {
            records.append(
                UploadBatchRecord(
                    batchKey: key,
                    phase: .inFlight(startedAt: migrationDate),
                    updatedAt: migrationDate
                )
            )
        }

        persistBatchRecordsUnlocked(records)
        defaults.removeObject(forKey: legacyCompletedBatchesKey)
        defaults.removeObject(forKey: legacyInFlightBatchesKey)
    }
}
