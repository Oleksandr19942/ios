//
//  FileUploadItem.swift
//  2ndOpinion
//

import SwiftUI

enum FileUploadItemState {
    case waiting
    case uploading(progress: Double)
    case uploaded
    case failed(String)
    case waitingForNetwork

    var isCancellable: Bool {
        switch self {
        case .uploaded: return false
        default: return true
        }
    }

    var statusText: String {
        switch self {
        case .waiting: return "upload.item.waiting".localized
        case .uploading: return "upload.item.uploading".localized
        case .uploaded: return "upload.item.uploaded".localized
        case .failed: return "upload.item.failed".localized
        case .waitingForNetwork: return "upload.item.waiting_network".localized
        }
    }
}

extension FileUploadItemState: Equatable {
    static func == (lhs: FileUploadItemState, rhs: FileUploadItemState) -> Bool {
        switch (lhs, rhs) {
        case (.waiting, .waiting): return true
        case (.uploading(let a), .uploading(let b)): return a == b
        case (.uploaded, .uploaded): return true
        case (.failed(let a), .failed(let b)): return a == b
        case (.waitingForNetwork, .waitingForNetwork): return true
        default: return false
        }
    }
}

struct FileUploadItem: Identifiable {
    let id: UUID
    let fileName: String
    let fileURL: URL
    let fileSizeBytes: Int64
    var thumbnail: UIImage?
    var state: FileUploadItemState

    init(attachment: TempAttachment) {
        self.id = UUID()
        let fileURL: URL
        switch attachment {
        case .image(let image, let url):
            self.fileName = url.lastPathComponent
            fileURL = url
            self.thumbnail = image
        case .document(let url):
            self.fileName = url.lastPathComponent
            fileURL = url
            self.thumbnail = nil
        }
        self.fileURL = fileURL
        self.fileSizeBytes = Self.fileSizeBytes(at: fileURL)
        self.state = .waiting
    }

    func uploadProgressSizeLabel(progress: Double) -> String {
        let clamped = min(max(progress, 0), 1)
        let uploadedBytes = Int64((Double(fileSizeBytes) * clamped).rounded())
        let uploaded = FileUploadByteFormatting.megabytesLabel(bytes: uploadedBytes)
        let total = FileUploadByteFormatting.megabytesLabel(bytes: fileSizeBytes)
        return "\(uploaded) / \(total)"
    }

    private static func fileSizeBytes(at url: URL) -> Int64 {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attributes[.size] as? NSNumber else {
            return 0
        }
        return size.int64Value
    }

    var progressSubtitle: String {
        switch state {
        case .uploading(let progress):
            return "\(Int(progress * 100))%"
        default:
            return state.statusText
        }
    }
}
