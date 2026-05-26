//
//  UploadRecoveryPolicy.swift
//  2ndOpinion
//
//  Timeouts, batch retention, and recovery decision logic for file uploads.
//

import Foundation

enum UploadRecovery {
    static let orphanJobTimeout: TimeInterval = 180
    /// Do not retry GraphQL while a foreground request may still be in flight on the server.
    static let inFlightGraphQLGracePeriod: TimeInterval = 120
    static let batchTTL: TimeInterval = 7 * 24 * 60 * 60
    static let maxStoredBatches = 50
}

enum UploadBatchStateMachine {
    static func batchKey(for paths: [String]) -> String {
        paths.sorted().joined(separator: "|")
    }

    static func recoveryDecision(
        job: PendingUploadJob,
        phase: UploadBatchPhase?,
        now: Date = Date()
    ) -> UploadRecoveryDecision {
        if case .completed = phase {
            return .skipAlreadyCompleted
        }
        if case .inFlight(let startedAt) = phase,
           now.timeIntervalSince(startedAt) < UploadRecovery.inFlightGraphQLGracePeriod {
            return .skipInFlightGrace
        }
        if job.s3UploadedAt != nil {
            return job.s3Paths.isEmpty ? .skipNoPaths : .recover
        }
        if now.timeIntervalSince(job.startedAt) > UploadRecovery.orphanJobTimeout {
            return job.s3Paths.isEmpty ? .skipNoPaths : .recover
        }
        return .skipTooRecent
    }

    static func prune(
        records: [UploadBatchRecord],
        now: Date = Date()
    ) -> [UploadBatchRecord] {
        let fresh = records.filter { now.timeIntervalSince($0.updatedAt) <= UploadRecovery.batchTTL }
        let sorted = fresh.sorted { $0.updatedAt > $1.updatedAt }
        if sorted.count <= UploadRecovery.maxStoredBatches {
            return sorted
        }
        return Array(sorted.prefix(UploadRecovery.maxStoredBatches))
    }

    static func upsertPhase(
        _ phase: UploadBatchPhase,
        for paths: [String],
        in records: [UploadBatchRecord],
        now: Date = Date()
    ) -> [UploadBatchRecord] {
        guard !paths.isEmpty else { return records }
        let key = batchKey(for: paths)
        var updated = records.filter { $0.batchKey != key }
        updated.append(
            UploadBatchRecord(batchKey: key, phase: phase, updatedAt: now)
        )
        return prune(records: updated, now: now)
    }

    static func removeBatch(
        for paths: [String],
        from records: [UploadBatchRecord]
    ) -> [UploadBatchRecord] {
        guard !paths.isEmpty else { return records }
        let key = batchKey(for: paths)
        return records.filter { $0.batchKey != key }
    }

    static func phase(
        for paths: [String],
        in records: [UploadBatchRecord]
    ) -> UploadBatchPhase? {
        guard !paths.isEmpty else { return nil }
        let key = batchKey(for: paths)
        return records.first { $0.batchKey == key }?.phase
    }
}
