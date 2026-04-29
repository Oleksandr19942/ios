//
//  ChatInterfaceExpandedPillOverlay.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.04.2026.
//


// MARK: - Expanded Pill Overlay

import SwiftUI

struct ChatInterfaceExpandedPillOverlay: View {
    @EnvironmentObject private var navigationManager: NavigationManager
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
    let onDeleteTap: () -> Void
    let onFilesTap: () -> Void
    let onBugReportSent: () -> Void

    @State private var isShowingMoreActions = false
    @State private var shouldRenderMenu = false
    @State private var isMenuExpanded = false
    @State private var showBugReportOverlay = false

    private let collapsedWidth: CGFloat = 200
    private let collapsedHeight: CGFloat = 44
    private let expandedHeight: CGFloat = 200
    private let menuHorizontalPadding: CGFloat = 10
    private static let contentTopSpacing: CGFloat = 8
    private static let overlayCloseAnimationDuration: TimeInterval = 0.3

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
                                        onReportTap: presentBugReportOverlay,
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

                if showBugReportOverlay {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                        .onTapGesture { showBugReportOverlay = false }

                    VStack {
                        Spacer(minLength: 0)
                        ReportBugsView(
                            onClose: { showBugReportOverlay = false },
                            onSubmitSuccess: onBugReportSent
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: showBugReportOverlay) { _, isPresented in
            navigationManager.isBugReportPresentedInChat = isPresented
        }
        .onDisappear {
            navigationManager.isBugReportPresentedInChat = false
        }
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

    private func presentBugReportOverlay() {
        closeMenu()
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.overlayCloseAnimationDuration) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showBugReportOverlay = true
            }
        }
    }
}
