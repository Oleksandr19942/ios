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
        !uploadItems.isEmpty && !isUploadingFromFiles && uploadItems.allSatisfy { $0.state == .uploaded }
    }

    var uploadedCount: Int {
        uploadItems.filter { $0.state == .uploaded }.count
    }

    var hasPartialUploadResult: Bool {
        guard !uploadItems.isEmpty, !isUploadingFromFiles else { return false }
        let uploaded = uploadedCount
        return uploaded > 0 && uploaded < uploadItems.count
    }

    func uploadStatusContext(isConnected: Bool) -> FileUploadStatusText.Context {
        FileUploadStatusText.Context(
            isUploading: isUploadingFromFiles,
            isWaitingForBackend: isWaitingForBackend,
            allUploadsFinished: allUploadsFinished,
            hasPartialUploadResult: hasPartialUploadResult,
            uploadedCount: uploadedCount,
            itemCount: uploadItems.count,
            isConnected: isConnected,
            displayProgress: displayProgress
        )
    }

    func uploadRowStatusText(for item: FileUploadItem, isConnected: Bool) -> String {
        FileUploadStatusText.rowSubtitle(
            for: item,
            context: uploadStatusContext(isConnected: isConnected)
        )
    }

    var estimatedSecondsRemaining: Int? {
        guard isUploadingFromFiles, displayProgress > 0.01, displayProgress < 0.995 else { return nil }

        if isWaitingForBackend {
            guard let started = backendCallStartedAt else { return nil }
            let phaseFraction = (displayProgress - 0.6) / 0.39
            guard phaseFraction > 0.01 else { return nil }
            let elapsed = Date().timeIntervalSince(started)
            let remaining = elapsed * (1.0 - phaseFraction) / phaseFraction
            return max(1, Int(ceil(remaining)))
        } else {
            guard let started = uploadStartedAt else { return nil }
            let elapsed = Date().timeIntervalSince(started)
            guard elapsed > 0 else { return nil }
            let remaining = elapsed * max(0.6 - displayProgress, 0) / max(displayProgress, 0.01)
            return max(1, Int(ceil(remaining)))
        }
    }

    @discardableResult
    func startUploadFromFiles(
        _ attachments: [TempAttachment],
        userId: String,
        in medicalRecordsViewModel: MedicalRecordsViewModel
    ) async -> Bool {
        guard !attachments.isEmpty else { return false }
        guard !isUploadingFromFiles else { return false }
        let itemsWithPaths: [(item: FileUploadItem, s3Path: String)] = attachments.map {
            let item = FileUploadItem(attachment: $0)
            let fileName = normalizeUploadFileName(item.fileName)
            return (item, "public/users/\(userId)/medical-records/\(fileName)")
        }

        uploadItems = itemsWithPaths.map { $0.item }
        uploadStartedAt = Date()
        displayProgress = 0
        isUploadingFromFiles = true

        UploadJobStore.shared.save(
            PendingUploadJob(
                s3Paths: [],
                userId: userId,
                startedAt: Date()
            )
        )

        UploadLocalNotificationService.scheduleFallback()

        var uploadedPaths: [String] = []

        await withTaskGroup(of: (UUID, String?).self) { group in
            for (item, s3Path) in itemsWithPaths {
                group.addTask { [weak self] in
                    guard let self else { return (item.id, nil) }
                    let path = await self.uploadSingleFile(item: item, s3Path: s3Path)
                    return (item.id, path)
                }
            }
            for await (_, path) in group {
                if let path { uploadedPaths.append(path) }
            }
        }
        UploadJobStore.shared.markS3PhaseCompleted(successfulPaths: uploadedPaths)

        if uploadedPaths.isEmpty {
            UploadJobStore.shared.clear()
        }

        if !uploadedPaths.isEmpty {
            backendCallStartedAt = Date()
            isWaitingForBackend = true
            startBackendProgressAnimation()

            while !Task.isCancelled {
                do {
                    UploadJobStore.shared.beginGraphQL(paths: uploadedPaths)
                    let results = try await repository.createMedicalRecordsFromFiles(
                        files: uploadedPaths,
                        userId: userId
                    )
                    UploadJobStore.shared.completeGraphQL(paths: uploadedPaths)
                    UploadJobStore.shared.clear()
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
                    break
                } catch {
                    if shouldRetryBackendCreate(error) {
                        for i in uploadItems.indices where uploadItems[i].state == .uploaded {
                            uploadItems[i].state = .waitingForNetwork
                        }
                        try? await Task.sleep(for: .seconds(2))
                        continue
                    }

                    // The backend might have created records even if the client mutation failed.
                    // Reconcile with server state before marking rows as failed.
                    let recovered = await UploadJobRecoveryService(
                        repository: repository,
                        jobStore: .shared
                    ).reconcileAndFinalizeIfPossible(
                        job: PendingUploadJob(
                            s3Paths: uploadedPaths,
                            userId: userId,
                            startedAt: uploadStartedAt ?? Date(),
                            s3UploadedAt: Date()
                        )
                    )
                    if recovered {
                        break
                    }

                    UploadJobStore.shared.failGraphQL(paths: uploadedPaths)
                    logUploadError(error)
                    for i in uploadItems.indices where uploadItems[i].state == .uploaded {
                        uploadItems[i].state = .failed(error.localizedDescription)
                    }
                    break
                }
            }

            stopBackendProgressAnimation()
            isWaitingForBackend = false
        }

        isUploadingFromFiles = false
        if allUploadsFinished {
            UploadLocalNotificationService.cancelAll()
        } else {
            UploadLocalNotificationService.updateFallback(
                result: UploadNotificationResult.fromFinishedUpload(
                    allUploadsFinished: allUploadsFinished,
                    hasPartialUploadResult: hasPartialUploadResult
                )
            )
        }

        return allUploadsFinished
    }

    func cancelUploadItem(id: UUID) {
        uploadItems.removeAll { $0.id == id }
    }

    func clearUploadItems() {
        progressAnimTask?.cancel()
        progressAnimTask = nil
        uploadItems = []
        isUploadingFromFiles = false
        isWaitingForBackend = false
        displayProgress = 0
        uploadStartedAt = nil
        backendCallStartedAt = nil
    }

    // MARK: - Private

    private func uploadSingleFile(item: FileUploadItem, s3Path: String) async -> String? {
        while !Task.isCancelled {
            guard let idx = uploadItems.firstIndex(where: { $0.id == item.id }) else { return nil }

            let previousProgress: Double
            switch uploadItems[idx].state {
            case .uploading(let progress):
                previousProgress = progress
            case .uploaded:
                return await backendFileReference(forStoragePath: s3Path)
            default:
                previousProgress = 0
            }

            uploadItems[idx].state = .uploading(progress: previousProgress)

            let uploadTask: StorageUploadFileTask
            if let contentType = FileTypeResolver.mimeType(from: item.fileURL.path) {
                uploadTask = Amplify.Storage.uploadFile(
                    path: .fromString(s3Path),
                    local: item.fileURL,
                    options: StorageUploadFileOperation.Request.Options(contentType: contentType)
                )
            } else {
                uploadTask = Amplify.Storage.uploadFile(
                    path: .fromString(s3Path),
                    local: item.fileURL
                )
            }

            do {
                for await progress in await uploadTask.progress {
                    guard let i = uploadItems.firstIndex(where: { $0.id == item.id }) else { return nil }
                    uploadItems[i].state = .uploading(progress: progress.fractionCompleted)
                    displayProgress = overallUploadProgress * 0.6
                }

                let storagePath = try await uploadTask.value
                guard let backendReference = await backendFileReference(forStoragePath: storagePath) else {
                    return nil
                }
                if let i = uploadItems.firstIndex(where: { $0.id == item.id }) {
                    uploadItems[i].state = .uploaded
                    displayProgress = overallUploadProgress * 0.6
                }
                UploadJobStore.shared.appendUploadedPath(backendReference)
                return backendReference
            } catch {
                guard let i = uploadItems.firstIndex(where: { $0.id == item.id }) else { return nil }
                if isRecoverableNetworkUploadError(error) {
                    uploadItems[i].state = .waitingForNetwork
                    try? await Task.sleep(for: .seconds(2))
                    continue
                }

                uploadItems[i].state = .failed(error.localizedDescription)
                logUploadError(error)
                return nil
            }
        }

        return nil
    }

    private func startBackendProgressAnimation() {
        displayProgress = min(displayProgress + 0.01, 0.99)
        let startValue = displayProgress
        let duration: Double = 45.0
        let startTime = Date()

        progressAnimTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { break }
                let elapsed = Date().timeIntervalSince(startTime)
                let t = min(elapsed / duration, 1.0)
                let eased = 1 - pow(1 - t, 2)
                self.displayProgress = startValue + eased * (0.99 - startValue)
                if t >= 1.0 { break }
                try? await Task.sleep(for: .milliseconds(200))
            }
        }
    }

    private func stopBackendProgressAnimation() {
        progressAnimTask?.cancel()
        progressAnimTask = nil
        displayProgress = 1.0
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

    /// Web passes a bare HTTPS URL (no signed query params) to `createMedicalRecordFromFile`.
    private func backendFileReference(forStoragePath storagePath: String) async -> String? {
        do {
            let url = try await Amplify.Storage.getURL(path: .fromString(storagePath))
            let cleanURL = url.deletingQueryParameters() ?? url
            return cleanURL.absoluteString
        } catch {
            logUploadError(error)
            return nil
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

    private func isRecoverableNetworkUploadError(_ error: Error) -> Bool {
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            return true
        }

        let message = error.localizedDescription.lowercased()
        return message.contains("offline")
            || message.contains("network")
            || message.contains("internet")
            || message.contains("timed out")
            || message.contains("not connected")
    }

    private func shouldRetryBackendCreate(_ error: Error) -> Bool {
        if isRecoverableNetworkUploadError(error) {
            return true
        }

        let message = error.localizedDescription.lowercased()
        if message.contains("unauthorized")
            || message.contains("forbidden")
            || message.contains("validation")
            || message.contains("invalid")
            || message.contains("not found") {
            return false
        }

        return message.contains("apierror")
            || message.contains("service")
            || message.contains("temporar")
            || message.contains("timeout")
            || message.contains("cancel")
            || message.contains("connection")
            || message.contains("request")
            || message.contains("unknown")
    }
}
