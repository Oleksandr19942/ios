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
    let onSearchTap: () -> Void
    let onRenameTap: () -> Void
    let onMoreTap: () -> Void
    let onFilesTap: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            if isShown {
                Rectangle()
                    .fill(Color.black.opacity(0.001))
                    .contentShape(Rectangle())
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                            isShown = false
                        }
                    }

                VStack {
                    contentCard
                        .padding(.horizontal, 16)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var contentCard: some View {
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
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                            isShown = false
                        }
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
                    title: "Delete".localized,
                    imageResource: .contextMenuDelete,
                    action: onMoreTap
                )

//                ChatContextMenuActionButton(
//                    title: "More".localized,
//                    imageResource: .moreOptions,
//                    action: onMoreTap
//                )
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
        .strongWhiteGlassCardStyle(cornerRadius: 32)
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
