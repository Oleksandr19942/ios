import Foundation

/// Normalizes file references for backend APIs — always `public/...` S3 storage keys.
enum S3StorageFileReference {
    static func isStorageKey(_ value: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.hasPrefix("public/") && !trimmed.contains("://")
    }

    static func storageKey(from raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if isStorageKey(trimmed) {
            return trimmed
        }

        guard let parsedURL = URL(string: trimmed), let scheme = parsedURL.scheme, !scheme.isEmpty else {
            let path = trimmed.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            return path.hasPrefix("public/") ? path : nil
        }

        var components = URLComponents(url: parsedURL, resolvingAgainstBaseURL: false)
        components?.query = nil
        components?.fragment = nil
        let path = (components?.url ?? parsedURL)
            .path
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard path.hasPrefix("public/") else { return nil }
        return path
    }

    static func storageKeys(from files: [String]) -> [String] {
        var normalized: [String] = []
        for file in files {
            guard let key = storageKey(from: file) else { continue }
            if !normalized.contains(key) {
                normalized.append(key)
            }
        }
        return normalized
    }

    static func fileName(from reference: String) -> String {
        if let key = storageKey(from: reference) {
            return (key as NSString).lastPathComponent
        }
        if isStorageKey(reference) {
            return (reference as NSString).lastPathComponent
        }
        return URL(string: reference)?.lastPathComponent ?? reference
    }
}
