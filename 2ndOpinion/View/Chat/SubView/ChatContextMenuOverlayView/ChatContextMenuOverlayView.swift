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

    var body: some View {
        ZStack(alignment: .top) {
            if isShown {
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        closeMenu()
                    }

                VStack {
                    contentStack
                        .padding(.horizontal, 16)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: isShown) { _, newValue in
            if !newValue {
                isShowingMoreActions = false
            }
        }
    }

    private var contentStack: some View {
        VStack(alignment: .trailing, spacing: 16) {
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
                    }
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
        .glassCardStyle(cornerRadius: 32, blurIntensity: 1)
    }

    private func closeMenu() {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
            isShowingMoreActions = false
            isShown = false
        }
    }
}

private struct ChatContextMenuActionButton: View {
    let title: String
    let imageResource: ImageResource
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(imageResource)
                    .font(.system(size: 22, weight: .medium))

                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .kerning(-0.41)
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(Color.black.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
