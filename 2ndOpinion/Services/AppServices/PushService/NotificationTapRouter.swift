//
//  NotificationTapRouter.swift
//  2ndOpinion
//

import Foundation

/// Routes notification tap payloads to navigation deep links.
/// Buffers taps that arrive before `NavigationService` subscribes (cold start).
enum NotificationTapRouter {
    private static let lock = NSLock()
    private static var pendingFollowUp: FollowUpNotificationDeepLink?
    private static var pendingUploadCategory: String?
    private static var lastHandledFingerprint: String?

    /// Returns `true` for user-visible remote notifications (tap-to-open), not silent pushes.
    static func shouldHandleColdStartRemoteNotification(_ userInfo: [AnyHashable: Any]) -> Bool {
        guard let aps = userInfo["aps"] as? [String: Any] else {
            return true
        }

        let isSilent = (aps["content-available"] as? Int) == 1
        let hasAlert = aps["alert"] != nil
        return hasAlert || !isSilent
    }

    static func categoryIdentifier(from userInfo: [AnyHashable: Any]) -> String {
        if let category = userInfo["category"] as? String, !category.isEmpty {
            return category
        }
        if let aps = userInfo["aps"] as? [String: Any],
           let category = aps["category"] as? String,
           !category.isEmpty {
            return category
        }
        return ""
    }

    static func alertBody(from userInfo: [AnyHashable: Any]) -> String? {
        alertText(from: userInfo, key: "body")
    }

    static func alertTitle(from userInfo: [AnyHashable: Any]) -> String? {
        alertText(from: userInfo, key: "title")
    }

    static func handle(
        userInfo: [AnyHashable: Any],
        categoryIdentifier: String,
        body: String?,
        title: String?
    ) {
        let fingerprint = makeFingerprint(
            userInfo: userInfo,
            categoryIdentifier: categoryIdentifier
        )

        lock.lock()
        if fingerprint == lastHandledFingerprint {
            lock.unlock()
            return
        }
        lastHandledFingerprint = fingerprint
        lock.unlock()

        let action = resolveAction(
            userInfo: userInfo,
            categoryIdentifier: categoryIdentifier,
            body: body,
            title: title
        )
        store(action)

        DispatchQueue.main.async {
            publish(action, userInfo: userInfo)
        }
    }

    @MainActor
    static func applyStoredDeepLinks(to navigation: NavigationService) {
        lock.lock()
        let followUp = pendingFollowUp
        let uploadCategory = pendingUploadCategory
        pendingFollowUp = nil
        pendingUploadCategory = nil
        lock.unlock()

        if let followUp {
            navigation.setPendingChatDeepLink(followUp)
        }

        switch uploadCategory {
        case UploadNotificationCategory.review:
            navigation.setPendingUploadDeepLink(.review)
        case UploadNotificationCategory.complete:
            navigation.setPendingUploadDeepLink(.complete)
        default:
            break
        }
    }

    private enum TapAction {
        case followUp(FollowUpNotificationDeepLink)
        case upload(categoryIdentifier: String)
        case unrecognized
    }

    private static func resolveAction(
        userInfo: [AnyHashable: Any],
        categoryIdentifier: String,
        body: String?,
        title: String?
    ) -> TapAction {
        if categoryIdentifier == UploadLocalNotificationService.uploadReviewCategory
            || categoryIdentifier == UploadLocalNotificationService.uploadCompleteCategory {
            return .upload(categoryIdentifier: categoryIdentifier)
        }

        if let deepLink = FollowUpNotificationDeepLinkEvents.deepLink(
            from: userInfo,
            body: body,
            title: title
        ) {
            return .followUp(deepLink)
        }

        return .unrecognized
    }

    private static func store(_ action: TapAction) {
        lock.lock()
        switch action {
        case .followUp(let deepLink):
            pendingFollowUp = deepLink
        case .upload(let categoryIdentifier):
            pendingUploadCategory = categoryIdentifier
        case .unrecognized:
            break
        }
        lock.unlock()
    }

    @MainActor
    private static func publish(_ action: TapAction, userInfo: [AnyHashable: Any]) {
        switch action {
        case .followUp(let deepLink):
            FollowUpNotificationDeepLinkEvents.post(deepLink)
        case .upload(let categoryIdentifier):
            UploadDeepLinkEvents.post(for: categoryIdentifier)
        case .unrecognized:
            FollowUpNotificationDeepLinkEvents.logUnrecognizedTapPayload(userInfo)
        }
    }

    private static func makeFingerprint(
        userInfo: [AnyHashable: Any],
        categoryIdentifier: String
    ) -> String {
        if let deepLink = FollowUpNotificationDeepLinkEvents.deepLink(
            from: userInfo,
            body: nil,
            title: nil
        ) {
            return "followup:\(deepLink.chatId):\(deepLink.notificationId ?? "")"
        }

        if categoryIdentifier == UploadLocalNotificationService.uploadReviewCategory
            || categoryIdentifier == UploadLocalNotificationService.uploadCompleteCategory {
            return "upload:\(categoryIdentifier)"
        }

        return "raw:\(String(describing: userInfo))"
    }

    private static func alertText(from userInfo: [AnyHashable: Any], key: String) -> String? {
        if let aps = userInfo["aps"] as? [String: Any] {
            if let alert = aps["alert"] as? [String: Any],
               let text = alert[key] as? String {
                let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
            if key == "body", let alert = aps["alert"] as? String {
                let trimmed = alert.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }

        if let text = userInfo[key] as? String {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { return trimmed }
        }

        return nil
    }
}
