import Foundation

enum ChatAIDocumentLoadError: Error {
    case remoteHTTPFailure
    case emptyPayload
}

protocol ChatAIDocumentDataLoading: Sendable {
    func loadData(from url: URL) -> Data?
    func loadData(fromRemoteURL url: URL) async throws -> Data
}

struct DefaultChatAIDocumentDataLoader: ChatAIDocumentDataLoading {
    func loadData(from url: URL) -> Data? {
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

    func loadData(fromRemoteURL url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200 ... 299).contains(httpResponse.statusCode) else {
            throw ChatAIDocumentLoadError.remoteHTTPFailure
        }

        guard !data.isEmpty, data.count <= ChatAIDocumentStaging.maxPDFBytes else {
            throw ChatAIDocumentLoadError.emptyPayload
        }

        return data
    }
}

struct ChatAIDocumentAttachmentResolver: Sendable {
    private let loader: any ChatAIDocumentDataLoading

    init(loader: any ChatAIDocumentDataLoading = DefaultChatAIDocumentDataLoader()) {
        self.loader = loader
    }

    func resolvePDFDocuments(
        localDocumentURLs: [URL],
        attachedFiles: [AIAttachedFileReference]
    ) async -> [ChatAIPDFDocument] {
        var documents: [ChatAIPDFDocument] = []
        var resolvedPersistentPaths = Set<String>()

        for attachedFile in attachedFiles where isPDFAttachment(attachedFile) {
            let pathKey = normalizedPersistentPath(attachedFile.persistentPath)
            guard !pathKey.isEmpty, !resolvedPersistentPaths.contains(pathKey) else { continue }

            guard let data = await loadPDFData(for: attachedFile) else { continue }

            resolvedPersistentPaths.insert(pathKey)
            documents.append(
                ChatAIPDFDocument(
                    filename: resolvedFilename(for: attachedFile),
                    data: data
                )
            )
        }

        for url in localDocumentURLs where url.pathExtension.lowercased() == "pdf" {
            if isLocalURLCoveredByResolvedAttachment(
                url,
                attachedFiles: attachedFiles,
                resolvedPersistentPaths: resolvedPersistentPaths
            ) {
                continue
            }

            let localPathKey = localDocumentDedupeKey(for: url)
            guard !resolvedPersistentPaths.contains(localPathKey),
                  let data = loader.loadData(from: url) else {
                continue
            }

            resolvedPersistentPaths.insert(localPathKey)
            documents.append(ChatAIPDFDocument(filename: url.lastPathComponent, data: data))
        }

        return documents
    }

    private func loadPDFData(for attachedFile: AIAttachedFileReference) async -> Data? {
        if let fileURL = URL(string: attachedFile.accessURL),
           fileURL.isFileURL,
           let data = loader.loadData(from: fileURL) {
            return data
        }

        guard let remoteURL = URL(string: attachedFile.accessURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = remoteURL.scheme?.lowercased(),
              scheme == "https" || scheme == "http" else {
            return nil
        }

        return try? await loader.loadData(fromRemoteURL: remoteURL)
    }

    private func isLocalURLCoveredByResolvedAttachment(
        _ localURL: URL,
        attachedFiles: [AIAttachedFileReference],
        resolvedPersistentPaths: Set<String>
    ) -> Bool {
        let localFilenameKey = normalizedFilenameKey(localURL.lastPathComponent)
        guard !localFilenameKey.isEmpty else { return false }

        return attachedFiles.contains { attachedFile in
            guard isPDFAttachment(attachedFile) else { return false }
            let pathKey = normalizedPersistentPath(attachedFile.persistentPath)
            guard resolvedPersistentPaths.contains(pathKey) else { return false }
            return normalizedFilenameKey(resolvedFilename(for: attachedFile)) == localFilenameKey
        }
    }

    private func resolvedFilename(for file: AIAttachedFileReference) -> String {
        let trimmedName = file.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            return trimmedName
        }

        if let url = URL(string: file.accessURL) {
            let lastPath = url.lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
            if !lastPath.isEmpty {
                return lastPath
            }
        }

        return "attachment.pdf"
    }

    private func isPDFAttachment(_ file: AIAttachedFileReference) -> Bool {
        let name = file.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let accessURL = file.accessURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return ChatAIAttachmentKind.isPDF(filenameOrURL: name)
            || ChatAIAttachmentKind.isPDF(filenameOrURL: accessURL)
            || ChatAIAttachmentKind.isPDF(filenameOrURL: file.persistentPath)
    }

    private func normalizedPersistentPath(_ persistentPath: String) -> String {
        persistentPath.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func normalizedFilenameKey(_ filename: String) -> String {
        filename.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func localDocumentDedupeKey(for url: URL) -> String {
        "local:\(url.standardizedFileURL.path.lowercased())"
    }
}

enum ChatAIAttachmentKind {
    static func isPDF(filenameOrURL value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        if let url = URL(string: trimmed), let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" {
            return url.pathExtension.lowercased() == "pdf"
        }

        let path = trimmed.split(separator: "?").first.map(String.init) ?? trimmed
        return URL(fileURLWithPath: path).pathExtension.lowercased() == "pdf"
    }

    static func isImage(filenameOrURL value: String) -> Bool {
        let supported: Set<String> = ["jpg", "jpeg", "png", "heic", "heif", "webp", "gif", "bmp", "tiff"]
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        if let url = URL(string: trimmed), let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" {
            return supported.contains(url.pathExtension.lowercased())
        }

        let path = trimmed.split(separator: "?").first.map(String.init) ?? trimmed
        return supported.contains(URL(fileURLWithPath: path).pathExtension.lowercased())
    }
}
