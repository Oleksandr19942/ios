//
//  UploadNotificationResult.swift
//  2ndOpinion
//

import UserNotifications

enum UploadNotificationCategory {
    static let complete = "UPLOAD_COMPLETE"
    static let review = "UPLOAD_REVIEW"
}

enum UploadNotificationResult {
    case allSucceeded
    case partial
    case allFailed
}

extension UploadNotificationResult {
    static func fromFinishedUpload(
        allUploadsFinished: Bool,
        hasPartialUploadResult: Bool
    ) -> UploadNotificationResult {
        if allUploadsFinished {
            return .allSucceeded
        }
        if hasPartialUploadResult {
            return .partial
        }
        return .allFailed
    }

    static func fromCreateResults(_ results: [MedicalRecordFromFileResult]) -> UploadNotificationResult {
        let succeeded = results.filter { $0.success == true }.count
        let total = results.count
        if succeeded == total {
            return .allSucceeded
        }
        if succeeded > 0 {
            return .partial
        }
        return .allFailed
    }

    func apply(to content: UNMutableNotificationContent) {
        switch self {
        case .allSucceeded:
            content.title = "upload.notification.complete.title".localized
            content.body = "upload.notification.complete.body".localized
            content.categoryIdentifier = UploadNotificationCategory.complete
        case .partial:
            content.title = "upload.notification.partial.title".localized
            content.body = "upload.notification.partial.body".localized
            content.categoryIdentifier = UploadNotificationCategory.review
        case .allFailed:
            content.title = "upload.notification.failed.title".localized
            content.body = "upload.notification.failed.body".localized
            content.categoryIdentifier = UploadNotificationCategory.review
        }
        content.sound = .default
    }
}
