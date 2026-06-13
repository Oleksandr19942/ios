import Foundation

struct ChatAIFileAttachmentEnrichmentManager {
    func resolveAssistantFileMetadata(
        _ fileMetadata: [AIAssistantFileMetadata],
        attachedFiles: [AIAttachedFileReference]
    ) -> [AIResolvedFileMetadata] {
        let normalizedAttachedFiles = attachedFiles.compactMap { file -> AIAttachedFileReference? in
            let persistentPath = file.persistentPath.trimmingCharacters(in: .whitespacesAndNewlines)
            let accessURL = file.accessURL.trimmingCharacters(in: .whitespacesAndNewlines)
            let name = file.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !persistentPath.isEmpty, !accessURL.isEmpty else { return nil }
            return AIAttachedFileReference(
                persistentPath: persistentPath,
                accessURL: accessURL,
                name: name,
                fileSize: file.fileSize?.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }

        let attachedByPath = Dictionary(uniqueKeysWithValues: normalizedAttachedFiles.map { ($0.persistentPath, $0) })
        let attachedByName = Dictionary(grouping: normalizedAttachedFiles) {
            $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        }

        var orderedPaths: [String] = []
        var mergedByPath: [String: AIResolvedFileMetadata] = [:]

        for item in fileMetadata {
            let normalizedPath = item.path?.trimmingCharacters(in: .whitespacesAndNewlines)
            let normalizedName = item.name?.trimmingCharacters(in: .whitespacesAndNewlines)
            let informationType = item.informationType?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fileDescription = item.fileDescription?.trimmingCharacters(in: .whitespacesAndNewlines)
            let structuredInformation = item.structuredInformation?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fileSize = item.fileSize?.trimmingCharacters(in: .whitespacesAndNewlines)

            var resolvedPath = normalizedPath
            if resolvedPath?.isEmpty != false {
                if let normalizedName,
                   let matches = attachedByName[normalizedName.lowercased()],
                   matches.count == 1 {
                    resolvedPath = matches[0].persistentPath
                } else if normalizedAttachedFiles.count == 1 {
                    resolvedPath = normalizedAttachedFiles[0].persistentPath
                }
            }

            guard let resolvedPath, !resolvedPath.isEmpty else { continue }
            let attachedMetadata = attachedByPath[resolvedPath]
            let resolvedFileSize = fileSize?.isEmpty == false ? fileSize : attachedMetadata?.fileSize

            guard fileDescription?.isEmpty == false
                    || informationType?.isEmpty == false
                    || structuredInformation?.isEmpty == false
                    || resolvedFileSize?.isEmpty == false else {
                continue
            }

            if mergedByPath[resolvedPath] == nil {
                orderedPaths.append(resolvedPath)
            }

            let existing = mergedByPath[resolvedPath]
            mergedByPath[resolvedPath] = AIResolvedFileMetadata(
                path: resolvedPath,
                informationType: informationType?.isEmpty == false ? informationType : existing?.informationType,
                fileDescription: fileDescription?.isEmpty == false ? fileDescription : existing?.fileDescription,
                structuredInformation: structuredInformation?.isEmpty == false ? structuredInformation : existing?.structuredInformation,
                fileSize: resolvedFileSize?.isEmpty == false ? resolvedFileSize : existing?.fileSize
            )
        }

        return orderedPaths.compactMap { mergedByPath[$0] }
    }
}
