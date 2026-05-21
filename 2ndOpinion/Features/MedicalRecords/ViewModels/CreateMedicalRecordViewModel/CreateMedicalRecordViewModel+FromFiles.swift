//
//  CreateMedicalRecordViewModel+FromFiles.swift
//  2ndOpinion
//

import Amplify
import FirebaseCrashlytics
import Foundation
import SwiftUI

extension CreateMedicalRecordViewModel {

    var overallUploadProgress: Double {
        guard !uploadItems.isEmpty else { return 0 }
        let total = uploadItems.reduce(0.0) { acc, item in
            switch item.state {
            case .uploading(let p): return acc + p
            case .uploaded: return acc + 1.0
            default: return acc
            }
        }
        return total / Double(uploadItems.count)
    }

    var allUploadsFinished: Bool {
        !uploadItems.isEmpty && uploadItems.allSatisfy { $0.state == .uploaded }
    }

    var uploadedCount: Int {
        uploadItems.filter { $0.state == .uploaded }.count
    }

    /// Upload session ended with at least one success and at least one failure (e.g. 2 of 3).
    var hasPartialUploadResult: Bool {
        guard !uploadItems.isEmpty, !isUploadingFromFiles else { return false }
        let uploaded = uploadedCount
        return uploaded > 0 && uploaded < uploadItems.count
    }

    var estimatedSecondsRemaining: Int? {
        guard isUploadingFromFiles else { return nil }
        let fraction = overallUploadProgress
        guard fraction > 0.01, fraction < 1, let started = uploadStartedAt else { return nil }
        let elapsed = Date().timeIntervalSince(started)
        let remaining = elapsed * (1 - fraction) / fraction
        return max(1, Int(ceil(remaining)))
    }

    // MARK: - Public API

    /// Uploads attachments to S3, then calls createMedicalRecordFromFile mutation.
    /// Returns true if all uploads succeeded.
    @discardableResult
    func startUploadFromFiles(
        _ attachments: [TempAttachment],
        userId: String,
        in medicalRecordsViewModel: MedicalRecordsViewModel
    ) async -> Bool {
        guard !attachments.isEmpty else { return false }

        uploadItems = attachments.map { FileUploadItem(attachment: $0) }
        uploadStartedAt = Date()
        isUploadingFromFiles = true

        var uploadedPaths: [String] = []

        await withTaskGroup(of: (UUID, String?).self) { group in
            for item in uploadItems {
                group.addTask { [weak self] in
                    guard let self else { return (item.id, nil) }
                    let path = await self.uploadSingleFile(item: item, userId: userId)
                    return (item.id, path)
                }
            }
            for await (_, path) in group {
                if let path { uploadedPaths.append(path) }
            }
        }

        if !uploadedPaths.isEmpty {
            do {
                let results = try await repository.createMedicalRecordsFromFiles(
                    files: uploadedPaths,
                    userId: userId
                )
                applyCreateResults(results)

                let createdRecordIds = results.compactMap { result -> String? in
                    guard result.success == true, let id = result.medicalRecordId, !id.isEmpty else {
                        return nil
                    }
                    return id
                }

                if !createdRecordIds.isEmpty {
                    await medicalRecordsViewModel.addCreatedRecordsAnimated(
                        recordIds: createdRecordIds,
                        userId: userId
                    )
                }
            } catch {
                logUploadError(error)
            }
        }

        isUploadingFromFiles = false
        return allUploadsFinished
    }

    func cancelUploadItem(id: UUID) {
        uploadItems.removeAll { $0.id == id }
    }

    func clearUploadItems() {
        uploadItems = []
        isUploadingFromFiles = false
        uploadStartedAt = nil
    }

    // MARK: - Private

    private func uploadSingleFile(item: FileUploadItem, userId: String) async -> String? {
        guard let idx = uploadItems.firstIndex(where: { $0.id == item.id }) else { return nil }
        uploadItems[idx].state = .uploading(progress: 0)

        let fileName = normalizeUploadFileName(item.fileName)
        let filePath = "public/users/\(userId)/medical-records/\(fileName)"

        let uploadTask = Amplify.Storage.uploadFile(
            path: .fromString(filePath),
            local: item.fileURL
        )

        do {
            for await progress in await uploadTask.progress {
                if let i = uploadItems.firstIndex(where: { $0.id == item.id }) {
                    uploadItems[i].state = .uploading(progress: progress.fractionCompleted)
                }
            }
            let path = try await uploadTask.value
            if let i = uploadItems.firstIndex(where: { $0.id == item.id }) {
                uploadItems[i].state = .uploaded
            }
            return path
        } catch {
            if let i = uploadItems.firstIndex(where: { $0.id == item.id }) {
                uploadItems[i].state = .failed(error.localizedDescription)
            }
            logUploadError(error)
            return nil
        }
    }

    private func applyCreateResults(_ results: [MedicalRecordFromFileResult]) {
        for result in results {
            guard let fileName = result.fileName,
                  let idx = uploadItems.firstIndex(where: { $0.fileName == fileName }) else { continue }
            if result.success == true {
                uploadItems[idx].state = .uploaded
            } else {
                uploadItems[idx].state = .failed(result.error ?? "Unknown error")
            }
        }
    }

    private func normalizeUploadFileName(_ name: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(.init(charactersIn: "._-"))
        return name
            .components(separatedBy: allowed.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "_")
    }

    private func logUploadError(_ error: Error) {
        Crashlytics.crashlytics().record(error: error)
        Crashlytics.crashlytics().log("createRecordsFromFiles: \(error.localizedDescription)")
        errorMessage = error.localizedDescription
    }
}
