//
//  ChatMainTab.swift
//  2ndOpinion
//
//  Created by Codex on 20.04.2026.
//

import Foundation

enum ChatMainTab: String, CaseIterable, Hashable {
    case chat
    case notes

    var title: String {
        switch self {
        case .chat:
            return "Chat".localized
        case .notes:
            return "Notes".localized
        }
    }
}
