//
//  ChatList.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct ChatList: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var navigationManager: NavigationService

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
        .sheet(isPresented: $showFilesView) {
            FilesView(topPadding: 24)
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
                onLeadingButtonTap: {
                    onLeadingHeaderButtonTap()
                    showFilesView = true
                },
                onTrailingButtonTap: onTrailingHeaderButtonTap
            )
            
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
                    summaryViewModel.isFetchingChatSummaries = false
                    navigationManager.navigate(to: .chat)
                    if shouldDismissOnChatSelection {
                        onTrailingHeaderButtonTap()
                    }
                }
            },
            contextMenu: {
                EditChatView(
                    isPinned: chatViewModel.isChatPinned(chat),
                    onRename: {
                        selectedChatForRename = chat
                        chatViewModel.forceFullWidthSidebar = true
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            showRenamePopup = true
                        }
                    },
                    onUnpin: {
                        chatViewModel.removePinnedState(for: chat)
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

    private var contextMenuPreviewShape: RoundedCorner {
        RoundedCorner(radius: 16, corners: .allCorners)
    }

    private var contextMenuPreviewWidth: CGFloat {
        min(UIScreen.main.bounds.width - 32, 360)
    }
    
    var body: some View {
        if #available(iOS 16.0, *) {
            interactiveRow
                .contextMenu {
                    contextMenu()
                } preview: {
                    contextMenuPreview
                }
        } else {
            interactiveRow
                .contextMenu {
                    contextMenu()
                }
        }
    }

    private var interactiveRow: some View {
        rowCard(
            shape: RoundedCorner(radius: 32, corners: corners),
            showsDivider: !isLast
        )
            .contentShape(Rectangle())
            .onTapGesture {
                onTap()
            }
    }

    private var contextMenuPreview: some View {
        rowCard(shape: contextMenuPreviewShape, showsDivider: false)
            .frame(width: contextMenuPreviewWidth, alignment: .leading)
    }

    @ViewBuilder
    private func rowCard(shape: RoundedCorner, showsDivider: Bool) -> some View {
        VStack(spacing: 0) {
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
            
            if showsDivider {
                Divider()
                    .padding(.horizontal)
            }
        }
        .background(shape.fill(Color.white))
        .clipShape(shape)
        .compositingGroup()
    }
}
