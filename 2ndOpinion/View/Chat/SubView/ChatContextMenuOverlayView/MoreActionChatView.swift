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
            .frame(height: 44)

            CustomMenuButton(
                title: "Delete".localized,
                icon: "ic_trash_red",
                action: onDeleteTap,
                foregroundColor: .red
            )
            .padding(.bottom, 4)
            .frame(height: 44)
        }
        .frame(width: 238)
        .glassCardStyle(cornerRadius: 32,shadow: .bottom, blurIntensity: 1)
    }
}

#Preview {
    MoreActionChatView(
        pinTitle: "Pin conversation",
        onPinTap: {},
        onDeleteTap: {}
    )
}
