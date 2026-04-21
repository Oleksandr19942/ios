//
//  ChatInterfaceContextHeaderPill.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatInterfaceContextHeaderPill: View {
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    let isMenuShown: Bool
    let onTap: () -> Void
    var titleOverride: String? = nil
    var subtitleOverride: String? = nil
    var leadingImageResource: ImageResource? = nil
    var showAvatar: Bool = true
    var showsDisclosure: Bool = true

    var body: some View {
        HStack(spacing: 8) {
            ChatInterfaceContextHeaderPillContent(
                isSavedMessages: isSavedMessages,
                chatTopic: chatTopic,
                userDisplayName: userDisplayName,
                avatarImage: avatarImage,
                initials: initials,
                showAvatar: showAvatar,
                titleOverride: titleOverride,
                subtitleOverride: subtitleOverride,
                leadingImageResource: leadingImageResource
            )

            if showsDisclosure {
                Image(.openChatDetail)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            } else if leadingImageResource != nil {
                Color.clear
                    .frame(width: 32, height: 32)
            } else if showAvatar {
                Color.clear
                    .frame(width: 32, height: 32)
            }
        }
        .padding(.horizontal, 6)
        .frame(width: 200, height: 44)
        .glassCardStyle(shadow: .top)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .opacity(isMenuShown ? 0 : 1)
        .allowsHitTesting(!isMenuShown)
    }
}
