//
//  UploadNotifications.swift
//  2ndOpinion
//
//  Local notification categories, result mapping, and scheduling for file uploads.
//

import FirebaseCrashlytics
import UserNotifications

// MARK: - Categories & result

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

// MARK: - Scheduling

enum UploadLocalNotificationService {
    static let uploadCompleteCategory = UploadNotificationCategory.complete
    static let uploadReviewCategory = UploadNotificationCategory.review

    private static let resultIdentifier = "upload_complete"
    private static let fallbackIdentifier = "upload_fallback"

    static func scheduleFallback() {
        let content = UNMutableNotificationContent()
        content.title = "upload.notification.fallback.title".localized
        content.body = "upload.notification.fallback.body".localized
        content.sound = .default
        content.categoryIdentifier = uploadCompleteCategory

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [fallbackIdentifier])

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 120, repeats: false)
        let request = UNNotificationRequest(
            identifier: fallbackIdentifier,
            content: content,
            trigger: trigger
        )
        center.add(request) { error in
            if let error {
                Crashlytics.crashlytics().log("Failed to schedule fallback notification: \(error.localizedDescription)")
            }
        }
    }

    static func updateFallback(result: UploadNotificationResult) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            guard let existing = requests.first(where: { $0.identifier == fallbackIdentifier }),
                  let trigger = existing.trigger else { return }

            let content = UNMutableNotificationContent()
            result.apply(to: content)

            center.add(UNNotificationRequest(
                identifier: fallbackIdentifier,
                content: content,
                trigger: trigger
            ), withCompletionHandler: nil)
        }
    }

    static func schedule(result: UploadNotificationResult) {
        let content = UNMutableNotificationContent()
        result.apply(to: content)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [fallbackIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [fallbackIdentifier])
        center.removePendingNotificationRequests(withIdentifiers: [resultIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [resultIdentifier])

        let request = UNNotificationRequest(
            identifier: resultIdentifier,
            content: content,
            trigger: nil
        )
        center.add(request) { error in
            if let error {
                Crashlytics.crashlytics().log("Failed to schedule upload notification: \(error.localizedDescription)")
            }
        }
    }

    static func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [resultIdentifier, fallbackIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [resultIdentifier, fallbackIdentifier])
    }
}
