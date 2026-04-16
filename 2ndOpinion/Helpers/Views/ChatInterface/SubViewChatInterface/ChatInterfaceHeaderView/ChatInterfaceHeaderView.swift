//
//  ChatInterfaceHeaderView.swift
//  2ndOpinion
//
//  Created by Codex on 13.03.2026.
//

import SwiftUI

struct ChatInterfaceHeaderView: View {
    @EnvironmentObject var navigationManager: NavigationManager
    private static let contentTopSpacing: CGFloat = 8
    private static let defaultCenterContentWidth: CGFloat = 128
    private static let ukrainianCenterContentWidth: CGFloat = 153

    let selectedMainTab: ChatNotesSegmentedControl.Tab
    let onSelectMainTab: (ChatNotesSegmentedControl.Tab) -> Void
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
                .allowsHitTesting(!isShowingFiles)

                Spacer(minLength: 0)

                if isShowingFiles {
                    Color.clear
                        .frame(width: 44, height: 44)
                } else if shouldShowTrailingAvatarButton {
                    UniversalCircleButton(action: onTrailingHeaderButtonTap) {
                        ZStack {
                            UserAvatarView()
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

}

private struct ChatInterfaceHeaderCenterContent: View {
    let shouldShowChatNotesSegmentedControl: Bool
    let selectedMainTab: ChatNotesSegmentedControl.Tab
    let onSelectMainTab: (ChatNotesSegmentedControl.Tab) -> Void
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
                    isMenuShown: isMenuShown,
                    onTap: onContextHeaderTap
                )
            }
        }
    }
}

private struct ChatInterfaceContextHeaderPillContent: View {
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    var showAvatar: Bool = true
    var titleOverride: String? = nil
    var subtitleOverride: String? = nil
    var leadingImageResource: ImageResource? = nil

    private var title: String {
        if let titleOverride {
            return titleOverride
        }

        if isSavedMessages {
            return "Notes".localized
        }

        let normalizedTopic = chatTopic?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return normalizedTopic.isEmpty ? "new_chat".localized : normalizedTopic
    }

    var body: some View {
        HStack(spacing: 8) {
            if let leadingImageResource {
                Image(leadingImageResource)
                    .frame(width: 32, height: 32)
            } else if showAvatar {
                ChatInterfaceHeaderPillAvatar(avatarImage: avatarImage, initials: initials)
            }

            VStack(alignment: .center) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .truncationMode(.tail)

                if let subtitleOverride {
                    Text(subtitleOverride)
                        .font(.system(size: 12, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.56))
                        .lineLimit(1)
                        .truncationMode(.tail)
                } else if !isSavedMessages {
                    Text(userDisplayName)
                        .font(.system(size: 12, weight: .regular))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.56))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
}

private struct ChatInterfaceContextHeaderPill: View {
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

// MARK: - Expanded Pill Overlay

struct ChatInterfaceExpandedPillOverlay: View {
    @Binding var isShown: Bool
    let isSavedMessages: Bool
    let chatTopic: String?
    let userDisplayName: String
    let avatarImage: UIImage?
    let initials: String
    let pinActionTitle: String
    let onSearchTap: () -> Void
    let onRenameTap: () -> Void
    let onPinConversationTap: () -> Void
    let onShareTap: () -> Void
    let onDeleteTap: () -> Void
    let onFilesTap: () -> Void

    @State private var isShowingMoreActions = false
    @State private var shouldRenderMenu = false
    @State private var isMenuExpanded = false

    private let collapsedWidth: CGFloat = 200
    private let collapsedHeight: CGFloat = 44
    private let expandedHeight: CGFloat = 200
    private let menuHorizontalPadding: CGFloat = 10
    private static let contentTopSpacing: CGFloat = 8

    private var menuAnimation: Animation {
        .spring(response: 0.44, dampingFraction: 0.92, blendDuration: 0.1)
    }

    var body: some View {
        GeometryReader { proxy in
            let expandedWidth = max(1, proxy.size.width - (menuHorizontalPadding * 2))

            ZStack(alignment: .top) {
                if shouldRenderMenu {
                    Rectangle()
                        .fill(Color.black.opacity(isMenuExpanded ? 0.001 : 0.0001))
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .onTapGesture { closeMenu() }

                    VStack {
                        VStack(spacing: 8) {
                            mainContentCard(expandedWidth: expandedWidth)
                            if isShowingMoreActions {
                                HStack {
                                    Spacer()
                                    MoreActionChatView(
                                        pinTitle: pinActionTitle,
                                        onPinTap: onPinConversationTap,
                                        onShareTap: onShareTap,
                                        onDeleteTap: onDeleteTap
                                    )
                                }
                                .padding(.horizontal, menuHorizontalPadding)
                                .transition(.opacity)
                            }
                        }
                        Spacer()
                    }
                    .padding(.top, Self.contentTopSpacing)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: isShown) { _, newValue in
            if newValue {
                shouldRenderMenu = true
                isMenuExpanded = false
                DispatchQueue.main.async {
                    withAnimation(menuAnimation) {
                        isMenuExpanded = true
                    }
                }
            } else {
                guard isMenuExpanded else { return }
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    isMenuExpanded = false
                    shouldRenderMenu = false
                    isShowingMoreActions = false
                }
            }
        }
    }

    private func mainContentCard(expandedWidth: CGFloat) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Button {
                    closeMenu()
                } label: {
                    Image(.closeAccount)
                        .frame(width: 24, height: 24)
                }
                .padding(.top, 8)
                .padding(.leading, 16)
                .buttonStyle(.plain)

                ChatInterfaceContextHeaderPillContent(
                    isSavedMessages: isSavedMessages,
                    chatTopic: chatTopic,
                    userDisplayName: userDisplayName,
                    avatarImage: avatarImage,
                    initials: initials,
                    showAvatar: false
                )
                .padding(.top, isMenuExpanded ? 8 : 0)
                .padding(.trailing, 36)
                .animation(.spring(response: 0.32, dampingFraction: 0.9), value: isMenuExpanded)
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)

            HStack(spacing: 8) {
                PillMenuActionButton(
                    title: "Search".localized,
                    imageResource: .searchChatG,
                    action: onSearchTap
                )

                PillMenuActionButton(
                    title: "Rename".localized,
                    imageResource: .renameChatG,
                    action: onRenameTap
                )
                PillMenuActionButton(
                    title: "More".localized,
                    imageResource: .moreOptions,
                    action: {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                            isShowingMoreActions.toggle()
                        }
                    },
                    isOverlayVisible: isShowingMoreActions
                )
            }
            .padding(.horizontal, 8)

            Button(action: onFilesTap) {
                HStack(spacing: 14) {
                    Image(.fikesChatG)
                        .frame(width: 24, height: 24)

                    Text("Files".localized)
                        .customFont(style: .bodyLRegular)
                        .foregroundStyle(.black)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .frame(width: 24, height: 24)
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 40)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 8)
            .padding(.top, 12)
        }
        .frame(width: expandedWidth, height: expandedHeight, alignment: .top)
        .frame(
            width: isMenuExpanded ? expandedWidth : collapsedWidth,
            height: isMenuExpanded ? expandedHeight : collapsedHeight,
            alignment: .top
        )
        .glassCardStyle(cornerRadius: 32)
    }

    private func closeMenu() {
         isShowingMoreActions = false
        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            isMenuExpanded = false
            isShown = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            shouldRenderMenu = false
        }
    }
}

private struct PillMenuActionButton: View {
    let title: String
    let imageResource: ImageResource
    let action: () -> Void
    var isOverlayVisible: Bool = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(imageResource)
                    .renderingMode(.template)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(isOverlayVisible ? Color.gray.opacity(0.65) : .black)

                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .kerning(-0.41)
                    .foregroundStyle(isOverlayVisible ? Color.gray.opacity(0.65) : .black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(Color.black.opacity(0.04))
            .overlay {
                if isOverlayVisible {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .opacity(0.35)
                        .overlay {
                            Color.gray.opacity(0.06)
                        }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
