//
//  ImageViewerViewModel.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import SwiftUI

@MainActor
final class ImageViewerViewModel: ObservableObject {

    enum Source {
        case attachments([customFilesType])
        case remoteURL(String)
        case localFile(URL)
        case cachedImage(UIImage)
    }

    let source: Source
    @Published var currentIndex: Int

    private var loadedImages: [Int: UIImage] = [:]
    private var loadedPDFData: [Int: Data] = [:]

    init(attachments: [customFilesType], initialIndex: Int = 0) {
        self.source = .attachments(attachments)
        self.currentIndex = attachments.isEmpty ? 0 : max(0, min(initialIndex, attachments.count - 1))
    }

    init(fileUrl: String) {
        self.source = .remoteURL(fileUrl)
        self.currentIndex = 0
    }

    init(localURL: URL) {
        self.source = .localFile(localURL)
        self.currentIndex = 0
    }

    init(cachedImage: UIImage) {
        self.source = .cachedImage(cachedImage)
        self.currentIndex = 0
    }

    var currentAttachment: customFilesType? {
        guard case .attachments(let list) = source else { return nil }
        return list[safe: currentIndex]
    }

    func setLoadedMedia(image: UIImage?, pdfData: Data?, at index: Int) {
        if let image { loadedImages[index] = image }
        if let pdfData { loadedPDFData[index] = pdfData }
    }

    func shareCurrentFile() {
        switch source {
        case .localFile(let url):
            FileSharingService.share(fileAt: url)

        case .cachedImage(let image):
            FileSharingService.share(image)

        case .remoteURL, .attachments:
            shareFromLoadedMedia(at: currentIndex)
        }
    }

    private func shareFromLoadedMedia(at index: Int) {
        if let image = loadedImages[index] {
            FileSharingService.share(image)
            return
        }

        if let pdfData = loadedPDFData[index] {
            FileSharingService.sharePDF(data: pdfData, preferredFilename: currentAttachment?.name)
        }
    }
}

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
