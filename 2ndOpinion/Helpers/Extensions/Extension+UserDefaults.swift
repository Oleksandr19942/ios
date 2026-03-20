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
}
