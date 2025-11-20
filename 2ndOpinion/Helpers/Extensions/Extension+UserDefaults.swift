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
    }

    var lastActiveChatId: String? {
        get { string(forKey: Keys.lastActiveChatId) }
        set { set(newValue, forKey: Keys.lastActiveChatId) }
    }
}
