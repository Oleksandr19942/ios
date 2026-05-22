//
//  ChatInterfaceHeaderView.swift
//  2ndOpinion
//
//  Created by Codex on 13.03.2026.
//

import SwiftUI

struct ChatInterfaceHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationService
    @EnvironmentObject var userViewModel: UserViewModel
    private static let contentTopSpacing: CGFloat = 8
    private static let defaultCenterContentWidth: CGFloat = 128
    private static let ukrainianCenterContentWidth: CGFloat = 153

    let selectedMainTab: ChatMainTab
    let onSelectMainTab: (ChatMainTab) -> Void
    let onContextHeaderTap: () -> Void
    let onLeadingHeaderButtonTap: () -> Void
    let onTrailingHeaderButtonTap: () -> Void
    let onCreateChatButtonTap: () -> Void
    let onFilesBackTap: () -> Void
    let isSavedMessages: Bool
    let messageCount: Int
    let savedItemCount: Int
    let chatTopic: String?
    let filesSubtitle: String
    let user: UserDataModel?
    let activeAccount: User?
    let accountOverlayNamespace: Namespace.ID
    let accountOverlayHeroID: String
    let isMenuShown: Bool
    let isShowingFiles: Bool

    @State private var resolvedAvatarImage: UIImage?

    private var shouldShowChatNotesSegmentedControl: Bool {
        if isSavedMessages {
            return savedItemCount == 0
        }

        return messageCount == 0
    }

    private var shouldShowCenterSegmentedControl: Bool {
        if isShowingFiles {
            return false
        }

        if selectedMainTab == .notes {
            return true
        }

        return shouldShowChatNotesSegmentedControl
    }

    private var shouldShowTrailingAvatarButton: Bool {
        if isShowingFiles {
            return false
        }

        if selectedMainTab == .notes {
            return true
        }

        return shouldShowChatNotesSegmentedControl
    }

    private var centerContentWidth: CGFloat {
        guard shouldShowCenterSegmentedControl else {
            return Self.defaultCenterContentWidth
        }

        let isUkrainianLocale = Locale.current.identifier.lowercased().hasPrefix("uk")
        return isUkrainianLocale ? Self.ukrainianCenterContentWidth : Self.defaultCenterContentWidth
    }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: Self.contentTopSpacing)

            HStack(spacing: 12) {
                UniversalCircleButton(action: isShowingFiles ? onFilesBackTap : onLeadingHeaderButtonTap) {
                    if isShowingFiles {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                    } else {
                        Image(.menu)
                            .font(.system(size: 16, weight: .semibold))
                    }
                }

                Spacer(minLength: 0)

                ChatInterfaceHeaderCenterContent(
                    shouldShowChatNotesSegmentedControl: shouldShowCenterSegmentedControl,
                    selectedMainTab: selectedMainTab,
                    onSelectMainTab: onSelectMainTab,
                    onContextHeaderTap: onContextHeaderTap,
                    isSavedMessages: isSavedMessages,
                    chatTopic: chatTopic,
                    filesSubtitle: filesSubtitle,
                    userDisplayName: user?.displayableName ?? "",
                    avatarImage: resolvedAvatarImage,
                    initials: resolvedInitials,
                    isMenuShown: isMenuShown,
                    isShowingFiles: isShowingFiles
                )
                .frame(width: centerContentWidth, height: 44)
                .contentShape(Rectangle())
                .allowsHitTesting(!isShowingFiles)

                Spacer(minLength: 0)

                if isShowingFiles {
                    Color.clear
                        .frame(width: 44, height: 44)
                } else if shouldShowTrailingAvatarButton {
                    ZStack {
                        UserAvatarView(showsAccountMenu: true)
                        if !navigationManager.showAccountView {
                            Color.clear
                                .frame(width: 44, height: 44)
                                .matchedGeometryEffect(id: accountOverlayHeroID, in: accountOverlayNamespace)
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
        .onAppear { refreshAvatar() }
        .onChange(of: userViewModel.user?.avatar) { _, _ in refreshAvatar() }
        .onChange(of: userViewModel.activeAccount?.avatar) { _, _ in refreshAvatar() }
    }

    private func refreshAvatar() {
        let isSamePerson = userViewModel.user?.id == (user?.id ?? activeAccount?.id)
        let avatar = isSamePerson
            ? (userViewModel.user?.avatar ?? user?.avatar ?? activeAccount?.avatar)
            : (user?.avatar ?? activeAccount?.avatar)
        let userID = user?.id ?? activeAccount?.id
        Task {
            resolvedAvatarImage = await AvatarStorageService.loadImage(from: avatar, userID: userID)
        }
    }

    private var resolvedInitials: String {
        if let initials = user?.initials, !initials.isEmpty {
            return initials
        }

        return activeAccount?.initials ?? ""
    }

}
