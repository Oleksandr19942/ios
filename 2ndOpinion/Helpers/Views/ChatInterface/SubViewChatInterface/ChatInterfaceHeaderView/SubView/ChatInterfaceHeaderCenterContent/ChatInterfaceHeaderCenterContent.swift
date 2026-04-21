//
//  ChatInterfaceHeaderCenterContent.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//

import SwiftUI

struct ChatInterfaceHeaderCenterContent: View {
    let shouldShowChatNotesSegmentedControl: Bool
    let selectedMainTab: ChatMainTab
    let onSelectMainTab: (ChatMainTab) -> Void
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
        Group {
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
            } else if shouldShowChatNotesSegmentedControl {
                ChatMainSegmentedControl(selectedTab: selectedMainTab) { tab in
                    onSelectMainTab(tab)
                }
            } else {
                ChatInterfaceContextHeaderPill(
                    isSavedMessages: isSavedMessages,
                    chatTopic: chatTopic,
                    userDisplayName: userDisplayName,
                    avatarImage: avatarImage,
                    initials: initials,
                    isMenuShown: isMenuShown,
                    onTap: onContextHeaderTap
                )
            }
        }
    }
}
