//
//  FileUploadStatusText.swift
//  2ndOpinion
//

import Foundation

enum FileUploadStatusText {
    struct Context {
        let isUploading: Bool
        let isWaitingForBackend: Bool
        let allUploadsFinished: Bool
        let hasPartialUploadResult: Bool
        let uploadedCount: Int
        let itemCount: Int
        let isConnected: Bool
        let displayProgress: Double
    }

    static func bannerSubtitle(
        context: Context,
        overallProgress: Double
    ) -> String {
        if context.allUploadsFinished {
            return "upload.banner.complete_subtitle".localized
        }
        if context.hasPartialUploadResult {
            let unit = context.itemCount == 1
                ? "upload.banner.item".localized
                : "upload.banner.items".localized
            return String(
                format: "upload.banner.partial_subtitle".localized,
                context.uploadedCount,
                context.itemCount,
                unit
            )
        }
        if !context.isConnected {
            return "upload.banner.no_connection".localized
        }
        return String(
            format: "upload.banner.progress".localized,
            Int(overallProgress * 100)
        )
    }

    static func rowSubtitle(for item: FileUploadItem, context: Context) -> String {
        if context.allUploadsFinished {
            return "upload.item.uploaded".localized
        }
        if context.hasPartialUploadResult {
            switch item.state {
            case .failed:
                return item.state.statusText
            case .uploaded:
                return "upload.item.uploaded".localized
            default:
                let unit = context.itemCount == 1
                    ? "upload.banner.item".localized
                    : "upload.banner.items".localized
                return String(
                    format: "upload.banner.partial_subtitle".localized,
                    context.uploadedCount,
                    context.itemCount,
                    unit
                )
            }
        }
        if !context.isConnected {
            return "upload.banner.no_connection".localized
        }
        if context.isUploading {
            switch item.state {
            case .uploading(let progress):
                return item.uploadProgressSizeLabel(progress: progress)
            case .uploaded:
                let progress = context.isWaitingForBackend
                    ? min(max(context.displayProgress, 0), 1)
                    : 1
                return item.uploadProgressSizeLabel(progress: progress)
            case .waiting, .waitingForNetwork:
                return item.uploadProgressSizeLabel(progress: 0)
            default:
                return item.state.statusText
            }
        }
        return item.state.statusText
    }
}

enum FileUploadByteFormatting {
    private static let megabytesFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.numberStyle = .decimal
        formatter.locale = Locale.current
        return formatter
    }()

    static func megabytesLabel(bytes: Int64) -> String {
        let megabytes = Double(bytes) / 1_048_576.0
        let value = megabytesFormatter.string(from: NSNumber(value: megabytes))
            ?? String(format: "%.2f", megabytes)
        return "\(value) MB"
    }
}
