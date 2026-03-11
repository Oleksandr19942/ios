import Foundation

struct ChatAIFileAttachmentEnrichmentManager {
    private let inputBuilder: ChatAIConversationInputBuilder
    private let payloadParser: ChatAIAssistantPayloadParser

    init(
        inputBuilder: ChatAIConversationInputBuilder,
        payloadParser: ChatAIAssistantPayloadParser = ChatAIAssistantPayloadParser()
    ) {
        self.inputBuilder = inputBuilder
        self.payloadParser = payloadParser
    }

    func enrichAttachedFilesIfNeeded(
        attachedFiles: [AIAttachedFileReference],
        localDocumentURLs: [URL],
        outputFormatter: AIOutputFormatter,
        requestOneTurn: @escaping (
            _ input: Any,
            _ previousResponseID: String?,
            _ instructions: String,
            _ tools: [[String: Any]]
        ) async throws -> AIResponsesStreamTurnResult
    ) async throws -> [AIResolvedFileMetadata] {
        guard !attachedFiles.isEmpty else { return [] }

        let input = buildFileEnrichmentInput(
            attachedFiles: attachedFiles,
            localDocumentURLs: localDocumentURLs
        )

        let result = try await requestOneTurn(
            input,
            nil,
            inputBuilder.fileMetadataEnrichmentInstructions,
            []
        )

        let rawOutput = result.finalOutputText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !rawOutput.isEmpty else { return [] }

        let parsed = payloadParser.parseAssistantPayload(from: rawOutput, outputFormatter: outputFormatter)
        return resolveAssistantFileMetadata(parsed.files ?? [], attachedFiles: attachedFiles)
    }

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

    private func buildFileEnrichmentInput(
        attachedFiles: [AIAttachedFileReference],
        localDocumentURLs: [URL]
    ) -> [[String: Any]] {
        var content: [[String: Any]] = []

        if let manifest = inputBuilder.attachmentManifestText(for: attachedFiles) {
            content.append([
                "type": "input_text",
                "text": manifest
            ])
        }

        for file in attachedFiles where inputBuilder.isImageURLString(file.accessURL) {
            content.append([
                "type": "input_image",
                "image_url": file.accessURL,
                "detail": "high"
            ])
        }

        content.append(contentsOf: inputBuilder.buildLocalPDFInputItems(from: localDocumentURLs))

        let remainingFileLines = attachedFiles
            .map(\.accessURL)
            .filter { !inputBuilder.isImageURLString($0) && !inputBuilder.isPDFURLString($0) }
            .map { "- \($0)" }
        if !remainingFileLines.isEmpty {
            content.append([
                "type": "input_text",
                "text": "Additional file access URLs:\n\(remainingFileLines.joined(separator: "\n"))"
            ])
        }

        return [[
            "role": "user",
            "content": content
        ]]
    }
}
