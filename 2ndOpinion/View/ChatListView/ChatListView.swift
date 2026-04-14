//
//  ChatListView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI
import UIKit

private enum ChatListLayout {
    static var conversationRowWidth: CGFloat {
        UIScreen.main.bounds.width - 32
    }
}

struct ChatListView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var navigationManager: NavigationManager

    var selectedItem: Route
    var onLeadingHeaderButtonTap: () -> Void = {}
    var onTrailingHeaderButtonTap: () -> Void = {}
    var shouldDismissOnChatSelection: Bool = false
    
    @State private var searchTask: Task<Void, Never>?
    @State private var showDeletePopup = false
    @State private var selectedChatForDeletion: ChatData?
    @State private var showRenamePopup = false
    @State private var selectedChatForRename: ChatData?
    @State private var showFilesView = false
    
    private var visibleChats: [ChatData] {
        let normalizedQuery = chatViewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let filteredChats = chatViewModel.chats.filter { chat in
            guard let topic = chat.topic?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !topic.isEmpty else {
                return false
            }
            
            guard !normalizedQuery.isEmpty else { return true }
            return topic.lowercased().contains(normalizedQuery)
        }

        return Array(filteredChats.enumerated())
            .sorted { lhs, rhs in
                let leftIsPinned = chatViewModel.isChatPinned(lhs.element)
                let rightIsPinned = chatViewModel.isChatPinned(rhs.element)

                if leftIsPinned != rightIsPinned {
                    return leftIsPinned && !rightIsPinned
                }

                return lhs.offset < rhs.offset
            }
            .map(\.element)
    }

    var body: some View {
        ZStack {
            fullListLayout
            
            DeletePopupOverlay(
                chatViewModel: chatViewModel,
                isShown: $showDeletePopup,
                selectedChat: selectedChatForDeletion,
                userId: userViewModel.activeAccount?.id ?? userViewModel.user?.id
            )
            
            RenamePopupOverlay(
                isShown: $showRenamePopup,
                selectedChat: selectedChatForRename,
                chatViewModel: chatViewModel,
                usesManualKeyboardTracking: true
            )
        }
        .onChange(of: chatViewModel.searchText) {
            searchTask?.cancel()
            searchTask = Task {
                try? await Task.sleep(nanoseconds: 250_000_000)
                guard !Task.isCancelled, let userId = userViewModel.user?.id else { return }
                try? await chatViewModel.searchChats(
                    query: chatViewModel.searchText.isEmpty ? nil : chatViewModel.searchText,
                    userId: userId
                )
            }
        }
        .onDisappear {
            searchTask?.cancel()
            searchTask = nil
        }
    }
    
    private var fullListLayout: some View {
        VStack(spacing: 0) {
            ChatListHeaderView(
                searchText: $chatViewModel.searchText,
                isShowingFiles: showFilesView,
                onLeadingButtonTap: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if showFilesView {
                            showFilesView = false
                        } else {
                            onLeadingHeaderButtonTap()
                            showFilesView = true
                        }
                    }
                },
                onTrailingButtonTap: onTrailingHeaderButtonTap
            )

            if showFilesView {
                FilesView(
                    topPadding: 0,
                    showsHeader: false,
                    onClose: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showFilesView = false
                        }
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            } else {
                VStack(spacing: 0) {
                    Text("CONVERSATIONS".localized)
                        .font(.system(size: 16, weight: .medium))
                        .lineSpacing(4)
                        .foregroundColor(Color.black.opacity(0.32))
                        .padding(.top, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)

                    List {
                        ForEach(Array(visibleChats.enumerated()), id: \.element.id) { index, chat in
                            conversationListRow(chat, index: index, totalCount: visibleChats.count)
                                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.top, 8)
                    .refreshable {
                        if let userId = userViewModel.user?.id {
                            await chatViewModel.fetchChats(userId)
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showFilesView)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.background)
    }
    
    @ViewBuilder
    private func conversationListRow(_ chat: ChatData, index: Int, totalCount: Int) -> some View {
        let topic = (chat.topic ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let date = (chat.updatedAt ?? chat.createdAt)?.formatted(.dateTime.month(.abbreviated).day().year())
        let isLast = index == max(0, totalCount - 1)
        
        ChatListRowView(
            topic: topic,
            date: date,
            isPinned: chatViewModel.isChatPinned(chat),
            isLast: isLast,
            corners: rowCorners(for: index, totalCount: totalCount),
            onTap: {
                Task {
                    await chatViewModel.switchToChat(chat, skip: false)
                    summeryViewModel.isFetchingChatSummaries = false
                    navigationManager.navigate(to: .chat)
                    if shouldDismissOnChatSelection {
                        onTrailingHeaderButtonTap()
                    }
                }
            },
            contextMenu: {
                EditChatView(
                    onRename: {
                        selectedChatForRename = chat
                        chatViewModel.forceFullWidthSidebar = true
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            showRenamePopup = true
                        }
                    },
                    onDelete: {
                        selectedChatForDeletion = chat
                        chatViewModel.forceFullWidthSidebar = true
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            showDeletePopup = true
                        }
                    }
                )
            }
        )
    }

    private func rowCorners(for index: Int, totalCount: Int) -> UIRectCorner {
        if totalCount <= 1 {
            return .allCorners
        }

        if index == 0 {
            return [.topLeft, .topRight]
        }

        if index == totalCount - 1 {
            return [.bottomLeft, .bottomRight]
        }

        return []
    }
}

private struct ChatListRowView<ContextMenuContent: View>: View {
    let topic: String
    let date: String?
    let isPinned: Bool
    let isLast: Bool
    let corners: UIRectCorner
    let onTap: () -> Void
    @ViewBuilder let contextMenu: () -> ContextMenuContent

    private var rowHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(topic)
                    .lineLimit(1)
                    .font(.system(size: 16, weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(Color(hex: "#0A0A0A"))

                if let date {
                    Text(date)
                        .font(.system(size: 14))
                        .lineSpacing(6)
                        .foregroundStyle(Color.black.opacity(0.56))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isPinned {
                Image(.pinChat)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
    }

    private var rowCardContent: some View {
        VStack(spacing: 0) {
            rowHeader
            if !isLast {
                Divider()
                    .padding(.leading, isPinned ? 44 : 16)
            }
        }
    }

    var body: some View {
        rowCardContent
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
            }
            .background(Color.white)
            .clipShape(RoundedCorner(radius: 32, corners: corners))
            .contextMenu(menuItems: {
                contextMenu()
            }, preview: {
                rowCardContent
                    .frame(width: ChatListLayout.conversationRowWidth, alignment: .leading)
                    .background(Color.white)
                    .clipShape(RoundedCorner(radius: 32, corners: corners))
            })
    }
}
