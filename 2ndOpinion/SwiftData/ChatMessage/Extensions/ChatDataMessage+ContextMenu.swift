//
//  ChatDataMessage+ContextMenu.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 01.12.2025.
//

import Foundation

extension ChatDataMessage: ContextMenuItem {
    var contentText: String {
        content ?? ""
    }
}
