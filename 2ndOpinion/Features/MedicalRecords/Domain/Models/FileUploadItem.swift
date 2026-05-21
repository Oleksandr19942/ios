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
    var thumbnail: UIImage?
    var state: FileUploadItemState

    init(attachment: TempAttachment) {
        self.id = UUID()
        switch attachment {
        case .image(let image, let url):
            self.fileName = url.lastPathComponent
            self.fileURL = url
            self.thumbnail = image
        case .document(let url):
            self.fileName = url.lastPathComponent
            self.fileURL = url
            self.thumbnail = nil
        }
        self.state = .waiting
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
