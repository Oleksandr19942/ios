//
//  EditChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct EditChatView: View {
    var isPinned: Bool = false
    var onRename: (() -> Void)? = nil
    var onUnpin: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomMenuButton(
                title: "Rename".localized,
                icon: "renameChat",
                action: {
                    onRename?()
                },
                foregroundColor: .primary
            )

            if isPinned {
                CustomMenuButton(
                    title: "Unpin".localized,
                    icon: "pinChat",
                    action: {
                        onUnpin?()
                    },
                    foregroundColor: .primary
                )
            }

            CustomMenuButton(
                title: "Delete".localized,
                icon: "ic_trash_red",
                action: {
                    onDelete?()
                },
                foregroundColor: .red,
                role: .destructive
            )
        }
        .frame(width: 250)
    }
}

#Preview {
    EditChatView()
}
