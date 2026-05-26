//
//  UploadBatchReconciler.swift
//  2ndOpinion
//
//  Detects medical records already created on the server during an in-flight GraphQL window
//  so recovery does not call createMedicalRecordsFromFiles again.
//

import Amplify
import Foundation

enum UploadBatchReconciler {
    private static let createdAtGraceBeforeJobStart: TimeInterval = 30

    static func fileName(from s3Path: String) -> String {
        (s3Path as NSString).lastPathComponent
    }

    /// Returns record ids when every upload path already has a matching recent medical record.
    static func matchingRecordIds(
        for job: PendingUploadJob,
        in records: [MedicalRecord],
        now: Date = Date()
    ) -> [String]? {
        guard !job.s3Paths.isEmpty else { return nil }

        let requiredNames = Set(job.s3Paths.map(fileName(from:)))
        let windowStart = job.startedAt.addingTimeInterval(-createdAtGraceBeforeJobStart)
        var matchedRecordIds: [String] = []
        var matchedNames = Set<String>()

        for record in records {
            let recordId = record.id
            guard !recordId.isEmpty else { continue }
            guard let createdAt = record.createdAt?.foundationDate,
                  createdAt >= windowStart,
                  createdAt <= now else {
                continue
            }
            guard let attachments = record.attachments?.compactMap({ $0 }) else { continue }

            let attachmentTokens = attachments.flatMap { attachment -> [String] in
                [attachment.name, attachment.fileId, attachment.link]
                    .compactMap { $0 }
                    .filter { !$0.isEmpty }
            }

            for requiredName in requiredNames where !matchedNames.contains(requiredName) {
                let requiredPath = job.s3Paths.first { fileName(from: $0) == requiredName }
                let matches = attachmentTokens.contains { token in
                    if let requiredPath, token.contains(requiredPath) { return true }
                    return token.contains(requiredName)
                        || requiredName.contains(fileName(from: token))
                        || fileName(from: token) == requiredName
                }
                if matches {
                    matchedNames.insert(requiredName)
                    matchedRecordIds.append(recordId)
                }
            }
        }

        guard matchedNames == requiredNames else { return nil }
        return matchedRecordIds
    }
}
