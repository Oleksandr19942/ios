import Foundation

enum ChatAIDocumentStaging {
    private static let directoryName = "chat-ai-document-staging"
    static let maxPDFBytes = 20 * 1024 * 1024

    static func stagePDF(from sourceURL: URL) -> URL? {
        guard sourceURL.pathExtension.lowercased() == "pdf" else { return nil }

        let shouldStopAccessing = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if shouldStopAccessing {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        guard let data = try? Data(contentsOf: sourceURL),
              !data.isEmpty,
              data.count <= maxPDFBytes else {
            return nil
        }

        let destinationURL = stagingDirectoryURL()
            .appendingPathComponent("\(UUID().uuidString).pdf", isDirectory: false)

        do {
            try FileManager.default.createDirectory(
                at: stagingDirectoryURL(),
                withIntermediateDirectories: true
            )
            try data.write(to: destinationURL, options: .atomic)
            return destinationURL
        } catch {
            return nil
        }
    }

    static func removeStagingCopy(at url: URL) {
        let stagingRoot = stagingDirectoryURL().standardizedFileURL.path
        let normalizedURL = url.standardizedFileURL
        guard normalizedURL.path.hasPrefix(stagingRoot) else { return }
        try? FileManager.default.removeItem(at: normalizedURL)
    }

    static func removeStagingCopies(at urls: [URL]) {
        urls.forEach(removeStagingCopy)
    }

    private static func stagingDirectoryURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(directoryName, isDirectory: true)
    }
}
