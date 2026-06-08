//
//  Extension+UserDefaults.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.11.2025.
//

import Foundation

extension UserDefaults {
    private enum Keys {
        static let lastActiveChatId = "lastActiveChatId"
        static let pinnedChatIdsPrefix = "pinnedChatIds."
        static let followUpNotificationIdPrefix = "followUpNotificationId."
    }

    var lastActiveChatId: String? {
        get { string(forKey: Keys.lastActiveChatId) }
        set { set(newValue, forKey: Keys.lastActiveChatId) }
    }

    func pinnedChatIds(forUserId userId: String) -> [String] {
        guard !userId.isEmpty else { return [] }
        return stringArray(forKey: "\(Keys.pinnedChatIdsPrefix)\(userId)") ?? []
    }

    func setPinnedChatIds(_ chatIds: [String], forUserId userId: String) {
        guard !userId.isEmpty else { return }
        let key = "\(Keys.pinnedChatIdsPrefix)\(userId)"

        if chatIds.isEmpty {
            removeObject(forKey: key)
        } else {
            set(chatIds, forKey: key)
        }
    }

    /// The identifier of the most recently scheduled Care Follow-Up notification for a chat thread.
    /// Persisted so the assistant can cancel a pending notification later even when the original
    /// identifier is no longer present in the conversation context.
    func followUpNotificationId(forChatId chatId: String) -> String? {
        guard !chatId.isEmpty else { return nil }
        return string(forKey: "\(Keys.followUpNotificationIdPrefix)\(chatId)")
    }

    func setFollowUpNotificationId(_ notificationId: String?, forChatId chatId: String) {
        guard !chatId.isEmpty else { return }
        let key = "\(Keys.followUpNotificationIdPrefix)\(chatId)"

        if let notificationId, !notificationId.isEmpty {
            set(notificationId, forKey: key)
        } else {
            removeObject(forKey: key)
        }
    }
}
