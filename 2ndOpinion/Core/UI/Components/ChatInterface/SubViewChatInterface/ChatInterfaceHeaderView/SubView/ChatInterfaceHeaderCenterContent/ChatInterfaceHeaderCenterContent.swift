//
//  ChatInterfaceHeaderCenterContent.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatInterfaceHeaderCenterContent: View {
    let onContextHeaderTap: () -> Void
    let isSavedMessages: Bool
    let chatTopic: String?
    let filesSubtitle: String
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    let isMenuShown: Bool
    let isShowingFiles: Bool

    var body: some View {
        if isShowingFiles {
            ChatInterfaceContextHeaderPill(
                isSavedMessages: isSavedMessages,
                chatTopic: chatTopic,
                userDisplayName: userDisplayName,
                avatarImage: avatarImage,
                initials: initials,
                isMenuShown: isMenuShown,
                onTap: onContextHeaderTap,
                titleOverride: nil,
                subtitleOverride: filesSubtitle,
                leadingImageResource: nil,
                showAvatar: true,
                showsDisclosure: false
            )
        } else if isSavedMessages {
            Text("Notes")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(hex: "#0A0A0A"))
        } else if chatTopic != nil {
            ChatInterfaceContextHeaderPill(
                isSavedMessages: isSavedMessages,
                chatTopic: chatTopic,
                userDisplayName: userDisplayName,
                avatarImage: avatarImage,
                initials: initials,
                isMenuShown: isMenuShown,
                onTap: onContextHeaderTap
            )
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .scale(scale: 0.88, anchor: .center)),
                removal: .identity
            ))
        }
    }
}
