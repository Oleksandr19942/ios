//
//  UploadLocalNotificationService.swift
//  2ndOpinion
//

import FirebaseCrashlytics
import UserNotifications

struct UploadLocalNotificationService {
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
