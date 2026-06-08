//
//  FollowUpNotificationDeepLink.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 03.06.2026.
//

import Foundation
import FirebaseCrashlytics

/// Keys carried in the APNs/FCM payload of a Care Follow-Up notification.
/// Mirrors the backend scheduler record (`notificationType`, `entityId`, `notificationId`).
enum FollowUpNotificationPayloadKey {
    static let notificationType = "notificationType"
    static let entityId = "entityId"
    static let chatId = "chatId"
    static let notificationId = "notificationId"
    static let subtitle = "subtitle"
    static let payload = "payload"
}

/// Known `notificationType` values for Care Follow-Up notifications.
enum FollowUpNotificationType {
    static let triage = "FOLLOW_UP_TRIAGE"
}

/// Resolved deep-link target for a tapped/received Care Follow-Up notification.
struct FollowUpNotificationDeepLink: Equatable {
    let chatId: String
    let subtitle: String?
    let notificationId: String?
}

extension Notification.Name {
    static let followUpNotificationTapped = Notification.Name("com.secondopinion.followUpNotificationTapped")
}

enum FollowUpNotificationDeepLinkEvents {
    /// Resolves the target chat identifier from a notification payload, if it is a
    /// Care Follow-Up notification. Accepts either an explicit `notificationType` of
    /// `FOLLOW_UP_TRIAGE` or, defensively, the presence of an `entityId`/`chatId`.
    static func chatId(from userInfo: [AnyHashable: Any]) -> String? {
        let fields = normalizedFields(from: userInfo)

        if !isFollowUpNotification(fields) {
            return nil
        }

        let rawChatId = stringValue(from: fields[FollowUpNotificationPayloadKey.entityId])
            ?? stringValue(from: fields[FollowUpNotificationPayloadKey.chatId])
        return rawChatId
    }

    /// Builds a deep link from a delivered notification's payload and visible alert text.
    static func deepLink(
        from userInfo: [AnyHashable: Any],
        body: String?,
        title: String? = nil
    ) -> FollowUpNotificationDeepLink? {
        let fields = normalizedFields(from: userInfo)

        if !isFollowUpNotification(fields) {
            return nil
        }

        guard let chatId = stringValue(from: fields[FollowUpNotificationPayloadKey.entityId])
            ?? stringValue(from: fields[FollowUpNotificationPayloadKey.chatId]) else {
            return nil
        }

        let subtitle = resolvedSubtitle(from: fields, body: body, title: title)

        let notificationId = stringValue(from: fields[FollowUpNotificationPayloadKey.notificationId])

        return FollowUpNotificationDeepLink(
            chatId: chatId,
            subtitle: subtitle,
            notificationId: notificationId
        )
    }

    static func post(_ link: FollowUpNotificationDeepLink) {
        var userInfo: [AnyHashable: Any] = [FollowUpNotificationPayloadKey.chatId: link.chatId]
        if let subtitle = link.subtitle {
            userInfo[FollowUpNotificationPayloadKey.subtitle] = subtitle
        }
        if let notificationId = link.notificationId {
            userInfo[FollowUpNotificationPayloadKey.notificationId] = notificationId
        }
        NotificationCenter.default.post(name: .followUpNotificationTapped, object: nil, userInfo: userInfo)
    }

    /// Reconstructs a deep link from the `userInfo` posted by `post(_:)`.
    static func deepLink(fromEventUserInfo userInfo: [AnyHashable: Any]?) -> FollowUpNotificationDeepLink? {
        guard let userInfo,
              let chatId = (userInfo[FollowUpNotificationPayloadKey.chatId] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines),
              !chatId.isEmpty else {
            return nil
        }

        let subtitle = (userInfo[FollowUpNotificationPayloadKey.subtitle] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let notificationId = (userInfo[FollowUpNotificationPayloadKey.notificationId] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return FollowUpNotificationDeepLink(
            chatId: chatId,
            subtitle: subtitle?.isEmpty == false ? subtitle : nil,
            notificationId: notificationId?.isEmpty == false ? notificationId : nil
        )
    }

    /// Logs the raw payload when a follow-up deep link cannot be resolved.
    static func logUnrecognizedTapPayload(_ userInfo: [AnyHashable: Any]) {
        if let jsonData = try? JSONSerialization.data(withJSONObject: userInfo),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            Crashlytics.crashlytics().log("FollowUpDeepLink unrecognized tap payload: \(jsonString)")
        } else {
            Crashlytics.crashlytics().log("FollowUpDeepLink unrecognized tap payload: \(userInfo)")
        }
    }

    private static func isFollowUpNotification(_ fields: [String: Any]) -> Bool {
        if let type = stringValue(from: fields[FollowUpNotificationPayloadKey.notificationType]) {
            let normalized = type.uppercased()
            if normalized.contains("UPLOAD") {
                return false
            }
            if normalized == FollowUpNotificationType.triage
                || normalized.contains("FOLLOW_UP")
                || normalized.contains("FOLLOWUP") {
                return true
            }
        }

        return stringValue(from: fields[FollowUpNotificationPayloadKey.entityId]) != nil
            || stringValue(from: fields[FollowUpNotificationPayloadKey.chatId]) != nil
    }

    /// Flattens FCM/APNs `userInfo` into a single string-keyed dictionary.
    /// Handles nested `data` / `payload` objects and snake_case aliases from the backend.
    private static func normalizedFields(from userInfo: [AnyHashable: Any]) -> [String: Any] {
        var fields: [String: Any] = [:]

        func merge(_ source: [AnyHashable: Any]) {
            for (key, value) in source {
                guard let key = key as? String else { continue }
                fields[key] = value
            }
        }

        merge(userInfo)

        if let data = dictionaryValue(from: userInfo["data"]) {
            merge(data)
        }

        if let payload = dictionaryValue(from: userInfo[FollowUpNotificationPayloadKey.payload]) {
            merge(payload)
        } else if let payloadJSON = stringValue(from: userInfo[FollowUpNotificationPayloadKey.payload]),
                  let payloadData = payloadJSON.data(using: .utf8),
                  let payloadObject = try? JSONSerialization.jsonObject(with: payloadData) as? [AnyHashable: Any] {
            merge(payloadObject)
        }

        let aliases: [(String, String)] = [
            ("entity_id", FollowUpNotificationPayloadKey.entityId),
            ("chat_id", FollowUpNotificationPayloadKey.chatId),
            ("notification_id", FollowUpNotificationPayloadKey.notificationId),
            ("notification_type", FollowUpNotificationPayloadKey.notificationType),
            ("message", FollowUpNotificationPayloadKey.subtitle),
            ("body", FollowUpNotificationPayloadKey.subtitle),
            ("text", FollowUpNotificationPayloadKey.subtitle),
        ]

        for (alias, canonical) in aliases {
            if fields[canonical] == nil, let value = fields[alias] {
                fields[canonical] = value
            }
        }

        return fields
    }

    private static func resolvedSubtitle(
        from fields: [String: Any],
        body: String?,
        title: String?
    ) -> String? {
        let payloadSubtitle = stringValue(from: fields[FollowUpNotificationPayloadKey.subtitle])
        let trimmedBody = body?.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title?.trimmingCharacters(in: .whitespacesAndNewlines)

        if let payloadSubtitle { return payloadSubtitle }
        if let trimmedBody, !trimmedBody.isEmpty { return trimmedBody }
        if let trimmedTitle, !trimmedTitle.isEmpty { return trimmedTitle }
        return nil
    }

    private static func stringValue(from value: Any?) -> String? {
        if let string = value as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return nil
    }

    private static func dictionaryValue(from value: Any?) -> [AnyHashable: Any]? {
        if let dictionary = value as? [AnyHashable: Any] {
            return dictionary
        }
        if let dictionary = value as? [String: Any] {
            return dictionary
        }
        return nil
    }
}
