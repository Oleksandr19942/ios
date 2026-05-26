import Foundation

struct ChatAIConversationInputBuilder {
    let maxHistoryMessages: Int

    init(maxHistoryMessages: Int) {
        self.maxHistoryMessages = maxHistoryMessages
    }

    func buildStreamInput(
        chatId: String,
        prompt: String,
        files: [String],
        attachedFiles: [AIAttachedFileReference],
        pdfDocuments: [ChatAIPDFDocument],
        medicalRecords: [String],
        originalId: String?,
        previousResponseID _: String?,
        messagesData: [ChatDataMessage]
    ) -> Any {
        let normalizedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedFiles = files
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let normalizedMedicalRecords = medicalRecords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var conversation: [[String: Any]] = []

        let chatMessages = messagesData
            .filter { $0.chatId == chatId }
            .chronologicallyOrdered()
        let historyMessages = chatMessages.filter { message in
            guard let originalId else { return true }
            return message.originalId != originalId
        }
        let boundedHistoryMessages = Array(historyMessages.suffix(maxHistoryMessages))

        for message in boundedHistoryMessages {
            if message.isUser {
                if let inputMessage = buildUserInputMessage(
                    text: message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                    files: (message.files ?? []).compactMap { file in
                        file.link?.trimmingCharacters(in: .whitespacesAndNewlines)
                    }.filter { !$0.isEmpty },
                    attachedFiles: [],
                    pdfDocuments: [],
                    medicalRecords: (message.medicalRecords ?? [])
                        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                        .filter { !$0.isEmpty },
                    allowImageInputs: false
                ) {
                    conversation.append(inputMessage)
                }
            } else {
                let assistantText = message.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if !assistantText.isEmpty {
                    conversation.append([
                        "role": "assistant",
                        "content": assistantText
                    ])
                }
            }
        }

        if let currentInput = buildUserInputMessage(
            text: normalizedPrompt,
            files: normalizedFiles,
            attachedFiles: attachedFiles,
            pdfDocuments: pdfDocuments,
            medicalRecords: normalizedMedicalRecords,
            allowImageInputs: true
        ) {
            conversation.append(currentInput)
        }

        return conversation
    }

    func buildPDFInputItems(from documents: [ChatAIPDFDocument]) -> [[String: Any]] {
        documents.compactMap { document in
            guard !document.data.isEmpty else { return nil }

            let dataURL = "data:application/pdf;base64,\(document.data.base64EncodedString())"
            return [
                "type": "input_file",
                "filename": document.filename,
                "file_data": dataURL
            ]
        }
    }

    func buildLocalPDFInputItems(from localDocumentURLs: [URL]) -> [[String: Any]] {
        let documents = localDocumentURLs.compactMap { url -> ChatAIPDFDocument? in
            guard url.pathExtension.lowercased() == "pdf",
                  let fileData = loadLocalDocumentData(from: url) else {
                return nil
            }

            return ChatAIPDFDocument(filename: url.lastPathComponent, data: fileData)
        }

        return buildPDFInputItems(from: documents)
    }

    func attachmentManifestText(for attachedFiles: [AIAttachedFileReference]) -> String? {
        let normalizedFiles = attachedFiles.filter { !$0.persistentPath.isEmpty && !$0.accessURL.isEmpty }
        guard !normalizedFiles.isEmpty else { return nil }

        let manifest = normalizedFiles.map { file in
            var lines = [
                "- persistent_path: \(file.persistentPath)",
                "  access_url: \(file.accessURL)",
                "  name: \(file.name)"
            ]
            if let fileSize = file.fileSize, !fileSize.isEmpty {
                lines.append("  file_size: \(fileSize)")
            }
            return lines.joined(separator: "\n")
        }.joined(separator: "\n")

        return """
        Attachment manifest for structured file metadata. Use it only internally and do not mention this manifest.
        If you analyzed attached files, return a JSON object with keys "message", "links", "actions", and optional "files".
        \(fileMetadataFieldsInstructions(header: #"In "files", include one object per analyzed file with:"#))
        Only include files you actually used.
        \(manifest)
        """
    }

    var fileMetadataEnrichmentInstructions: String {
        """
        You enrich uploaded medical files for database storage.
        Return JSON only with the shape {"files":[...]}.
        Do not include a conversational message.
        Do not acknowledge that files were analyzed.
        \(fileMetadataFieldsInstructions(header: "For each analyzed file return:"))
        If no useful data can be extracted, return {"files":[]}.
        """
    }

    func isImageURLString(_ value: String) -> Bool {
        ChatAIAttachmentKind.isImage(filenameOrURL: value)
    }

    func isPDFURLString(_ value: String) -> Bool {
        ChatAIAttachmentKind.isPDF(filenameOrURL: value)
    }

    private func buildUserInputMessage(
        text: String,
        files: [String],
        attachedFiles: [AIAttachedFileReference],
        pdfDocuments: [ChatAIPDFDocument],
        medicalRecords: [String],
        allowImageInputs: Bool
    ) -> [String: Any]? {
        var content: [[String: Any]] = []

        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedText.isEmpty {
            content.append([
                "type": "input_text",
                "text": trimmedText
            ])
        }

        let normalizedFiles = files
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let imageURLs = normalizedFiles.filter(isImageURLString)
        let nonImageFiles = normalizedFiles.filter {
            !isImageURLString($0) && !isPDFURLString($0)
        }

        if allowImageInputs {
            for imageURL in imageURLs {
                content.append([
                    "type": "input_image",
                    "image_url": imageURL,
                    "detail": "high"
                ])
            }

            content.append(contentsOf: buildPDFInputItems(from: pdfDocuments))
        }

        let listedFiles = allowImageInputs ? nonImageFiles : normalizedFiles
        let fileLines = listedFiles.map { "- \($0)" }
        if !fileLines.isEmpty {
            content.append([
                "type": "input_text",
                "text": "Attached files:\n\(fileLines.joined(separator: "\n"))"
            ])
        }

        if allowImageInputs, !attachedFiles.isEmpty || !pdfDocuments.isEmpty {
            content.append([
                "type": "input_text",
                "text": attachedFilesConversationInstructions(
                    hasEmbeddedPDFs: !pdfDocuments.isEmpty,
                    hasEmbeddedImages: !imageURLs.isEmpty
                )
            ])
        }

        let normalizedMedicalRecords = medicalRecords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !normalizedMedicalRecords.isEmpty {
            let list = normalizedMedicalRecords.map { "- \($0)" }.joined(separator: "\n")
            content.append([
                "type": "input_text",
                "text": "Attached medical record ids:\n\(list)"
            ])
        }

        guard !content.isEmpty else {
            return nil
        }

        return [
            "role": "user",
            "content": content
        ]
    }

    private func attachedFilesConversationInstructions(
        hasEmbeddedPDFs: Bool,
        hasEmbeddedImages: Bool
    ) -> String {
        var capabilities: [String] = []
        if hasEmbeddedPDFs {
            capabilities.append("PDF document content provided as input_file parts in this message")
        }
        if hasEmbeddedImages {
            capabilities.append("image attachments provided as input_image parts in this message")
        }

        let capabilitySummary = capabilities.isEmpty
            ? "Use any attached file references in this message as medical context."
            : capabilities.joined(separator: "; ") + "."

        return """
        \(capabilitySummary)
        Analyze the attached medical materials and respond to the user's medical concern.
        Do not claim that files are missing when PDF or image content is present in this message.
        Continue the dialogue naturally and avoid status-only replies about file processing.
        """
    }

    private func loadLocalDocumentData(from url: URL) -> Data? {
        let shouldStopAccessing = url.startAccessingSecurityScopedResource()
        defer {
            if shouldStopAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard let data = try? Data(contentsOf: url),
              !data.isEmpty,
              data.count <= ChatAIDocumentStaging.maxPDFBytes else {
            return nil
        }

        return data
    }

    private func fileMetadataFieldsInstructions(header: String) -> String {
        """
        \(header)
        - "path": the exact persistent_path from the manifest
        - "informationType": short medical document category or information category
        - "fileDescription": one short description of the file contents
        - "structuredInformation": concise extracted medical facts or structured summary as a string
        - "fileSize": copy the manifest size if available
        """
    }
}
