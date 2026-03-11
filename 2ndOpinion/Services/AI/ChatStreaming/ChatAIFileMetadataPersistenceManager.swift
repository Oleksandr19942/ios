import Foundation
import Amplify
import SwiftData
import FirebaseCrashlytics

@MainActor
final class ChatAIFileMetadataPersistenceManager {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func mergeAttachments(
        _ files: [CustomDataFilesType],
        with fileMetadata: [AIResolvedFileMetadata]
    ) -> (files: [CustomDataFilesType], didUpdate: Bool) {
        var updatedFiles = files
        let metadataByPath = Dictionary(uniqueKeysWithValues: fileMetadata.map { ($0.path, $0) })
        var didUpdate = false

        for index in updatedFiles.indices {
            let path = updatedFiles[index].link?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard let metadata = metadataByPath[path] else { continue }

            if let informationType = metadata.informationType, !informationType.isEmpty {
                updatedFiles[index].informationType = informationType
                didUpdate = true
            }
            if let fileDescription = metadata.fileDescription, !fileDescription.isEmpty {
                updatedFiles[index].description = fileDescription
                didUpdate = true
            }
            if let structuredInformation = metadata.structuredInformation, !structuredInformation.isEmpty {
                updatedFiles[index].structuredInformation = structuredInformation
                didUpdate = true
            }
        }

        return (updatedFiles, didUpdate)
    }

    func updateLocalFileModels(with fileMetadata: [AIResolvedFileMetadata]) {
        var didSave = false

        for metadata in fileMetadata {
            let normalizedPath = metadata.path.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalizedPath.isEmpty else { continue }

            let descriptor = FetchDescriptor<FileDataModel>(
                predicate: #Predicate { $0.path == normalizedPath }
            )

            guard let files = try? modelContext.fetch(descriptor), !files.isEmpty else {
                continue
            }

            for file in files {
                if let informationType = metadata.informationType, !informationType.isEmpty {
                    file.informationType = informationType
                }
                if let fileDescription = metadata.fileDescription, !fileDescription.isEmpty {
                    file.fileDescription = fileDescription
                }
                if let structuredInformation = metadata.structuredInformation, !structuredInformation.isEmpty {
                    file.structuredInformation = structuredInformation
                }
                if let fileSize = metadata.fileSize,
                   !fileSize.isEmpty,
                   file.fileSize?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false {
                    file.fileSize = fileSize
                }
                file.updatedAt = Date()
                didSave = true
            }
        }

        guard didSave else { return }

        do {
            try modelContext.save()
        } catch {
            Crashlytics.crashlytics().record(error: error)
            Crashlytics.crashlytics().log("Failed to update local file metadata from AI: \(error.localizedDescription)")
        }
    }

    func updateRemoteFileRecords(
        with fileMetadata: [AIResolvedFileMetadata],
        currentUserMessageId: String
    ) async {
        let normalizedMessageId = currentUserMessageId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedMessageId.isEmpty else { return }

        let metadataByPath = Dictionary(uniqueKeysWithValues: fileMetadata.map { ($0.path, $0) })
        let request = GraphQLRequest<DataFromFile>.list(
            DataFromFile.self,
            where: DataFromFile.keys.messageId == normalizedMessageId
        )

        for attempt in 0..<3 {
            do {
                let result = try await Amplify.API.query(request: request)
                switch result {
                case .success(let remoteFiles):
                    let records = Array(remoteFiles)
                    if records.isEmpty, attempt < 2 {
                        try? await Task.sleep(nanoseconds: 300_000_000)
                        continue
                    }

                    for remoteFile in records {
                        let normalizedPath = remoteFile.path.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard let metadata = metadataByPath[normalizedPath] else { continue }

                        let updatedFile = DataFromFile(
                            id: remoteFile.id,
                            userId: remoteFile.userId,
                            name: remoteFile.name,
                            structuredInformation: metadata.structuredInformation ?? remoteFile.structuredInformation,
                            description: metadata.fileDescription ?? remoteFile.description,
                            type: remoteFile.type,
                            path: remoteFile.path,
                            thumbnail: remoteFile.thumbnail,
                            avatar: remoteFile.avatar,
                            owner: remoteFile.owner,
                            createdAt: remoteFile.createdAt,
                            updatedAt: Date().temporalDateTime,
                            chatId: remoteFile.chatId,
                            messageId: remoteFile.messageId,
                            medicalRecordId: remoteFile.medicalRecordId,
                            noteId: remoteFile.noteId,
                            isDeleted: remoteFile.isDeleted,
                            stage: remoteFile.stage,
                            informationType: metadata.informationType ?? remoteFile.informationType
                        )

                        do {
                            let mutation = try await Amplify.API.mutate(request: .update(updatedFile))
                            if case .failure(let error) = mutation {
                                Crashlytics.crashlytics().record(error: error)
                                Crashlytics.crashlytics().log("Failed to update remote file metadata. Error: \(error.localizedDescription)")
                            }
                        } catch {
                            Crashlytics.crashlytics().record(error: error)
                            Crashlytics.crashlytics().log("Unexpected error updating remote file metadata: \(error.localizedDescription)")
                        }
                    }
                    return
                case .failure(let error):
                    Crashlytics.crashlytics().record(error: error)
                    Crashlytics.crashlytics().log("Failed to load remote file metadata targets. Error: \(error.localizedDescription)")
                    return
                }
            } catch {
                Crashlytics.crashlytics().record(error: error)
                Crashlytics.crashlytics().log("Unexpected error loading remote file metadata targets: \(error.localizedDescription)")
                return
            }
        }
    }
}
