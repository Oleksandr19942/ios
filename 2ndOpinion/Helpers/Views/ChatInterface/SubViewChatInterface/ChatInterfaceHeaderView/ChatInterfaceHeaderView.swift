//
//  ChatInterfaceHeaderView.swift
//  2ndOpinion
//
//  Created by Codex on 13.03.2026.
//

import SwiftUI
import UIKit

struct ChatInterfaceHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationManager
    private static let contentTopSpacing: CGFloat = 8

    let selectedMainTab: ChatNotesSegmentedControl.Tab
    let onSelectMainTab: (ChatNotesSegmentedControl.Tab) -> Void
    let onContextHeaderTap: () -> Void
    let onLeadingHeaderButtonTap: () -> Void
    let onTrailingHeaderButtonTap: () -> Void
    let onCreateChatButtonTap: () -> Void
    let isSavedMessages: Bool
    let messageCount: Int
    let savedItemCount: Int
    let chatTopic: String?
    let user: UserDataModel?
    let activeAccount: User?
    let accountOverlayNamespace: Namespace.ID
    let accountOverlayHeroID: String

    private var shouldShowChatNotesSegmentedControl: Bool {
        if isSavedMessages {
            return savedItemCount == 0
        }

        return messageCount == 0
    }

    private var shouldShowCenterSegmentedControl: Bool {
        if selectedMainTab == .notes {
            return true
        }

        return shouldShowChatNotesSegmentedControl
    }

    private var shouldShowTrailingAvatarButton: Bool {
        if selectedMainTab == .notes {
            return true
        }

        return shouldShowChatNotesSegmentedControl
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: Self.contentTopSpacing)

            HStack(spacing: 12) {
                UniversalCircleButton(action: onLeadingHeaderButtonTap) {
                    Image(.menu)
                        .font(.system(size: 16, weight: .semibold))
                }

                Spacer(minLength: 0)

                ChatInterfaceHeaderCenterContent(
                    shouldShowChatNotesSegmentedControl: shouldShowCenterSegmentedControl,
                    selectedMainTab: selectedMainTab,
                    onSelectMainTab: onSelectMainTab,
                    onContextHeaderTap: onContextHeaderTap,
                    isSavedMessages: isSavedMessages,
                    chatTopic: chatTopic,
                    userDisplayName: user?.displayableName ?? "",
                    avatarImage: resolvedAvatarImage,
                    initials: resolvedInitials
                )
                .frame(width: 200, height: 44)

                Spacer(minLength: 0)

                if shouldShowTrailingAvatarButton {
                    UniversalCircleButton(action: onTrailingHeaderButtonTap) {
                        ZStack {
                            UserAvatarView()
                            // Ghost view participates in hero animation, without moving the visible avatar.
                            if !navigationManager.showAccountView {
                                Color.clear
                                    .frame(width: 44, height: 44)
                                    .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
                            }
                        }
                    }
                } else {
                    UniversalCircleButton(action: onCreateChatButtonTap) {
                        Image(.sideBarChat)
                            .font(.system(size: 16, weight: .medium))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(alignment: .top) {
            DirectionalBlurView(edge: .top)
                .frame(height: backdropHeight)
                .offset(y: -UIApplication.topSafeAreaInset)
        }
    }

    private var resolvedAvatarImage: UIImage? {
        if let avatar = user?.avatar?.toImage() {
            return avatar
        }

        return activeAccount?.avatar?.toImage()
    }

    private var resolvedInitials: String {
        if let initials = user?.initials, !initials.isEmpty {
            return initials
        }

        return activeAccount?.initials ?? ""
    }

    private var backdropHeight: CGFloat {
        UIApplication.topSafeAreaInset + 88
    }
}

private struct ChatInterfaceHeaderCenterContent: View {
    let shouldShowChatNotesSegmentedControl: Bool
    let selectedMainTab: ChatNotesSegmentedControl.Tab
    let onSelectMainTab: (ChatNotesSegmentedControl.Tab) -> Void
    let onContextHeaderTap: () -> Void
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String

    var body: some View {
        Group {
            if shouldShowChatNotesSegmentedControl {
                ChatNotesSegmentedControl(selectedTab: selectedMainTab) { tab in
                    onSelectMainTab(tab)
                }
            } else {
                ChatInterfaceContextHeaderPill(
                    isSavedMessages: isSavedMessages,
                    chatTopic: chatTopic,
                    userDisplayName: userDisplayName,
                    avatarImage: avatarImage,
                    initials: initials,
                    onTap: onContextHeaderTap
                )
            }
        }
    }
}

private struct ChatInterfaceContextHeaderPill: View {
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    let onTap: () -> Void

    private var title: String {
        if isSavedMessages {
            return "Notes".localized
        }

        let normalizedTopic = chatTopic?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return normalizedTopic.isEmpty ? "new_chat".localized : normalizedTopic
    }

    private var isDefaultTitle: Bool {
        !isSavedMessages &&
        (chatTopic?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    private var titleAlignment: Alignment {
        isDefaultTitle ? .center : .leading
    }

    private var titleTextAlignment: TextAlignment {
        isDefaultTitle ? .center : .leading
    }

    private var textStackAlignment: HorizontalAlignment {
        isDefaultTitle ? .center : .leading
    }

    var body: some View {
        HStack(spacing: 8) {
            ChatInterfaceHeaderPillAvatar(avatarImage: avatarImage, initials: initials)

            VStack(alignment: textStackAlignment, spacing: -1) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .frame(maxWidth: .infinity, alignment: titleAlignment)
                    .multilineTextAlignment(titleTextAlignment)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(userDisplayName)
                    .font(.system(size: 12, weight: .regular))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.black.opacity(0.56))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: titleAlignment)

            Image(.openChatDetail)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
        }
        .padding(.horizontal, 6)
        .frame(width: 200, height: 44)
        .glassCardStyle(shadow: .top)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

private struct ChatInterfaceHeaderPillAvatar: View {
    let avatarImage: UIImage?
    let initials: String

    var body: some View {
        Group {
            if let avatarImage {
                Image(uiImage: avatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(Color(.grey))
                        .frame(width: 32, height: 32)

                    Text(initials)
                        .foregroundColor(.grey153)
                        .customFont(style: .bodySRegular)
                }
                .overlay(
                    Circle()
                        .strokeBorder(Color.grey224, lineWidth: 1)
                )
            }
        }
    }
}
