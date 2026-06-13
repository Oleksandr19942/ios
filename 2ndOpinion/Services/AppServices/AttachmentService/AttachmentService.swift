//
//  AttachmentService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 25.06.2025.
//

import SwiftUI

@MainActor
class AttachmentService: ObservableObject {
    static let maxAttachmentsPerRecord = 5

    @Published var tempAttachments: [TempAttachment] = []

    private(set) var imageHashes: Set<Int> = []
    private(set) var documentPaths: Set<String> = []

    var canAddMoreAttachments: Bool {
        tempAttachments.count < Self.maxAttachmentsPerRecord
    }

    func addImage(_ image: UIImage) {
        guard canAddMoreAttachments else { return }

        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        let hash = data.hashValue
        guard !imageHashes.contains(hash) else {
            print("⚠️ Image already added, skipping.")
            return
        }

        let tempDir = FileManager.default.temporaryDirectory
        let fileName = UUID().uuidString + ".jpg"
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            tempAttachments.append(.image(image, fileURL))
            imageHashes.insert(hash)
        } catch {
            print("❌ Error saving image: \(error)")
        }
    }

    func addDocument(from url: URL) {
        guard canAddMoreAttachments else { return }

        guard url.startAccessingSecurityScopedResource() else {
            print("⚠️ Cannot access: \(url.lastPathComponent)")
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }

        let tempDir = FileManager.default.temporaryDirectory
        let destinationURL = tempDir.appendingPathComponent(url.lastPathComponent)

        guard !documentPaths.contains(destinationURL.path) else {
            print("⚠️ Document already added, skipping: \(url.lastPathComponent)")
            return
        }

        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: url, to: destinationURL)
            tempAttachments.append(.document(destinationURL))
            documentPaths.insert(destinationURL.path)
            print("📎 Added document: \(url.lastPathComponent)")
        } catch {
            print("❌ Failed to copy: \(error)")
        }
    }

    func remove(_ attachment: TempAttachment) {
        tempAttachments.removeAll { $0 == attachment }
        refreshHashesAndPaths()
    }

    func refreshHashesAndPaths() {
        imageHashes = Set(
            tempAttachments.compactMap {
                if case .image(let image, _) = $0,
                   let data = image.jpegData(compressionQuality: 0.8) {
                    return data.hashValue
                }
                return nil
            }
        )

        documentPaths = Set(
            tempAttachments.compactMap {
                if case .document(let url) = $0 {
                    return url.path
                }
                return nil
            }
        )
    }

    var existingAttachmentIdentifiers: [String] {
        tempAttachments.compactMap { attachment in
            switch attachment {
            case .image(_, let url), .document(let url):
                guard !url.isFileURL else { return nil }
                return url.absoluteString
            }
        }
    }

    var newLocalAttachments: [TempAttachment] {
        tempAttachments.filter { attachment in
            switch attachment {
            case .image(_, let url), .document(let url):
                return url.isFileURL
            }
        }
    }
    
    func clearAll() {
        tempAttachments.removeAll()
        imageHashes.removeAll()
        documentPaths.removeAll()
    }

    func mapFromCustomFiles(_ files: [customFilesType]) {
        clearAll()

        for file in files.prefix(Self.maxAttachmentsPerRecord) {
            guard let urlString = file.link ?? file.fileId,
                  !urlString.isEmpty else { continue }

            let mediaReference = S3StorageFileReference.storageKey(from: urlString) ?? urlString
            let isImage = file.type?.lowercased().contains("image") == true
                || FileTypeResolver.isImageURL(mediaReference)

            if isImage {
                let placeholderImage = UIImage(systemName: "photo") ?? UIImage()
                if let url = URL(string: urlString), url.scheme != nil {
                    tempAttachments.append(.image(placeholderImage, url))
                } else {
                    tempAttachments.append(.image(placeholderImage, URL(fileURLWithPath: mediaReference)))
                }
            } else if let url = URL(string: urlString), url.scheme != nil {
                tempAttachments.append(.document(url))
            } else {
                tempAttachments.append(.document(URL(fileURLWithPath: mediaReference)))
            }
        }

        refreshHashesAndPaths()
    }
}
