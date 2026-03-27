//
//  ChatContextMenuOverlayView.swift
//  2ndOpinion
//
//  Created by Codex on 18.03.2026.
//

import SwiftUI

struct ChatContextMenuOverlayView: View {
    @Binding var isShown: Bool
    let title: String
    let subtitle: String
    let pinActionTitle: String
    let onSearchTap: () -> Void
    let onRenameTap: () -> Void
    let onPinConversationTap: () -> Void
    let onDeleteTap: () -> Void
    let onFilesTap: () -> Void
    @State private var isShowingMoreActions = false
    @State private var shouldRenderMenu = false
    @State private var isMenuExpanded = false

    private let triggerViewWidth: CGFloat = 200
    private let triggerViewHeight: CGFloat = 44
    private let mainMenuHeight: CGFloat = 200
    private let menuHorizontalPadding: CGFloat = 16

    private var menuAnimation: Animation {
        .spring(response: 0.44, dampingFraction: 0.92, blendDuration: 0.1)
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                if shouldRenderMenu {
                    let availableWidth = max(1, proxy.size.width - (menuHorizontalPadding * 2))
                    let collapsedScaleX = min(1, triggerViewWidth / availableWidth)
                    let collapsedScaleY = min(1, triggerViewHeight / mainMenuHeight)

                Rectangle()
                        .fill(Color.black.opacity(isMenuExpanded ? 0.001 : 0.0001))
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .onTapGesture {
                        closeMenu()
                    }

                VStack {
                    contentStack
                        .padding(.horizontal, 16)
                            .scaleEffect(
                                x: isMenuExpanded ? 1 : collapsedScaleX,
                                y: isMenuExpanded ? 1 : collapsedScaleY,
                                anchor: .top
                            )
                            .opacity(isMenuExpanded ? 1 : 0)
                    Spacer()
                }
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
                withAnimation(menuAnimation) {
                    isMenuExpanded = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    shouldRenderMenu = false
                    isShowingMoreActions = false
                }
            }
        }
    }

    private var contentStack: some View {
        VStack(alignment: .trailing, spacing: 8) {
            mainContentCard

            if isShowingMoreActions {
                MoreActionChatView(
                    pinTitle: pinActionTitle,
                    onPinTap: onPinConversationTap,
                    onDeleteTap: onDeleteTap
                )
                .transition(.opacity)
            }
        }
    }

    private var mainContentCard: some View {
        VStack(spacing: 12) {
            ZStack {
                VStack(spacing: 2) {
                    Text(title)
                        .customFont(style: .bodyMMedium)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Color.black.opacity(0.48))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                
                HStack {
                    Button {
                        closeMenu()
                    } label: {
                        Image(.closeAccount)
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                }
            }
            .padding(.horizontal)

            HStack(spacing: 8) {
                ChatContextMenuActionButton(
                    title: "Search".localized,
                    imageResource: .searchChatG,
                    action: onSearchTap
                )

                ChatContextMenuActionButton(
                    title: "Rename".localized,
                    imageResource: .renameChatG,
                    action: onRenameTap
                )

                ChatContextMenuActionButton(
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
            .padding(.top, 8)
        }
        .frame(height: 200)
        .glassCardStyle(cornerRadius: 32)
    }

    private func closeMenu() {
        isShowingMoreActions = false
        isShown = false
    }
}

private struct ChatContextMenuActionButton: View {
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
