//
//  SavedItem.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 19.05.2025.
//

import Foundation

enum SavedItem: Identifiable, Equatable {
    case message(ChatDataMessage)
    case note(Note)

    var id: String {
        switch self {
        case .message(let msg):
            return "msg_\(msg.id)"
        case .note(let note):
            return "note_\(note.id)"
        }
    }

    var timestamp: Date {
        switch self {
        case .message(let msg): return msg.createdAt ?? Date()
        case .note(let note): return note.createdAt?.foundationDate ?? Date()
        }
    }

    var content: String {
        switch self {
        case .message(let msg): return msg.content ?? ""
        case .note(let note): return note.content ?? ""
        }
    }

    static func == (lhs: SavedItem, rhs: SavedItem) -> Bool {
        lhs.id == rhs.id
    }
}
