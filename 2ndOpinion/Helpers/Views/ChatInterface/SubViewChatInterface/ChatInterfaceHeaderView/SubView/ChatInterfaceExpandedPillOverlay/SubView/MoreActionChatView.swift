//
//  MoreActionChatView.swift
//  2ndOpinion
//
//  Created by Codex on 20.03.2026.
//

import SwiftUI

struct MoreActionChatView: View {
    let pinTitle: String
    let onPinTap: () -> Void
    let onShareTap: () -> Void
    let onDeleteTap: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            CustomMenuButton(
                title: pinTitle,
                icon: "pinChat",
                action: onPinTap,
                foregroundColor: .primary
            )
            .padding(.top, 4)
            
//            CustomMenuButton(
//                title: "Share".localized,
//                icon: "shareChatConversations",
//                action: onShareTap,
//                foregroundColor: .primary
//            )

            CustomMenuButton(
                title: "Delete".localized,
                icon: "ic_trash_red",
                action: onDeleteTap,
                foregroundColor: .red
            )
            .padding(.bottom, 4)
        }
        .frame(width: 238)
        .glassCardStyle(cornerRadius: 32, shadow: .bottom)
    }
}

#Preview {
    MoreActionChatView(
        pinTitle: "Pin conversation",
        onPinTap: {},
        onShareTap: {},
        onDeleteTap: {}
    )
}
