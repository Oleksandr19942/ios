//
//  UploadJobStore.swift
//  2ndOpinion
//

import FirebaseCrashlytics
import Foundation

struct PendingUploadJob: Codable {
    var s3Paths: [String]
    let userId: String
    let startedAt: Date
    var s3UploadedAt: Date?
}

final class UploadJobStore {
    static let shared = UploadJobStore()

    private let defaults = UserDefaults.standard
    private let key = "com.secondopinion.pendingUploadJob"

    func save(_ job: PendingUploadJob) {
        do {
            let data = try JSONEncoder().encode(job)
            defaults.set(data, forKey: key)
        } catch {
            Crashlytics.crashlytics().record(error: error)
        }
    }

    func loadPendingJob() -> PendingUploadJob? {
        guard let data = defaults.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(PendingUploadJob.self, from: data)
        } catch {
            Crashlytics.crashlytics().record(error: error)
            clear()
            return nil
        }
    }

    func appendUploadedPath(_ path: String) {
        guard var job = loadPendingJob() else { return }
        guard !job.s3Paths.contains(path) else { return }
        job.s3Paths.append(path)
        save(job)
    }

    func markS3PhaseCompleted(successfulPaths: [String]) {
        guard var job = loadPendingJob() else { return }
        job.s3Paths = successfulPaths
        job.s3UploadedAt = successfulPaths.isEmpty ? nil : Date()
        save(job)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }

    func claimPendingJob() -> PendingUploadJob? {
        guard let job = loadPendingJob() else { return nil }
        clear()
        return job
    }
}
