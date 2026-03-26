//
//  FileFetchScope.swift
//  2ndOpinion
//
//  Created by Codex on 26.03.2026.
//

import Foundation

enum FileFetchScope: Equatable, Hashable {
    case user(String)
    case chat(String)

    var cacheKey: String {
        switch self {
        case .user(let userId):
            "user:\(userId)"
        case .chat(let chatId):
            "chat:\(chatId)"
        }
    }

    var logDescription: String {
        switch self {
        case .user(let userId):
            "userId: \(userId)"
        case .chat(let chatId):
            "chatId: \(chatId)"
        }
    }
}
