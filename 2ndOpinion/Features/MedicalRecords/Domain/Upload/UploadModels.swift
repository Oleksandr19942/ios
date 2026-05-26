//
//  UploadModels.swift
//  2ndOpinion
//

import Foundation

// MARK: - Pending job (kill recovery)

struct PendingUploadJob: Codable {
    var s3Paths: [String]
    let userId: String
    let startedAt: Date
    var s3UploadedAt: Date?
}

// MARK: - Batch deduplication state

enum UploadBatchPhase: Equatable, Codable {
    case inFlight(startedAt: Date)
    case completed(at: Date)
}

struct UploadBatchRecord: Codable, Equatable {
    let batchKey: String
    var phase: UploadBatchPhase
    var updatedAt: Date
}

enum UploadRecoveryDecision: Equatable {
    case skipAlreadyCompleted
    case skipInFlightGrace
    case skipNoPaths
    case skipTooRecent
    case recover
}
