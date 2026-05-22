//
//  FileSharingService.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2026.
//

import UIKit
import UniformTypeIdentifiers

enum FileSharingService {

    static func share(_ image: UIImage) {
        ShareHelper.shareItems([image])
    }

    static func share(fileAt url: URL) {
        ShareHelper.shareFileURL(url)
    }

    static func sharePDF(data: Data, preferredFilename: String?) {
        let filename = sanitizedPDFFilename(preferredFilename)
        if let url = writeTemporaryFile(data: data, filename: filename) {
            ShareHelper.shareFileURL(url)
        } else {
            ShareHelper.shareItems([PDFActivityItem(data: data, filename: filename)])
        }
    }

    private static func sanitizedPDFFilename(_ preferred: String?) -> String {
        let raw = preferred?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let base = raw.isEmpty ? "document" : (raw as NSString).lastPathComponent
        return base.lowercased().hasSuffix(".pdf") ? base : "\(base).pdf"
    }

    private static func writeTemporaryFile(data: Data, filename: String) -> URL? {
        let container = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: container, withIntermediateDirectories: true)
            let url = container.appendingPathComponent(filename)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            #if DEBUG
            print("[FileSharingService] \(error)")
            #endif
            return nil
        }
    }
}

private final class PDFActivityItem: NSObject, UIActivityItemSource {
    let data: Data
    let filename: String

    init(data: Data, filename: String) {
        self.data = data
        self.filename = filename
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        data
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? {
        data
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        dataTypeIdentifierForActivityType activityType: UIActivity.ActivityType?
    ) -> String {
        UTType.pdf.identifier
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        subjectForActivityType activityType: UIActivity.ActivityType?
    ) -> String {
        filename
    }
}
