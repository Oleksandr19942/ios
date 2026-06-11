//
//  ChatList.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

// MARK: - Destination

private enum ChatListDestination: Hashable {
    case notes
    case mediaLibrary
}

// MARK: - ChatList

struct ChatList: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var summaryViewModel: SummaryViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var navigationManager: NavigationService

    var selectedItem: Route
    var onLeadingHeaderButtonTap: () -> Void = {}
    var onTrailingHeaderButtonTap: () -> Void = {}
    var onCreateChatButtonTap: () -> Void = {}
    var shouldDismissOnChatSelection: Bool = false

    @State private var searchTask: Task<Void, Never>?
    @State private var showDeletePopup = false
    @State private var selectedChatForDeletion: ChatData?
    @State private var showRenamePopup = false
    @State private var selectedChatForRename: ChatData?
    @State private var navigationPath: [ChatListDestination] = []
    @State private var lastSelectedAction: ChatListDestination?
    @FocusState private var isSearchFieldFocused: Bool

    private var normalizedSearchQuery: String {
        chatViewModel.searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var shouldShowEmptyState: Bool {
        visibleChats.isEmpty && normalizedSearchQuery.isEmpty
    }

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
        NavigationStack(path: $navigationPath) {
            ZStack {
                fullListLayout
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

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
                    usesManualKeyboardTracking: false
                )
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ChatListDestination.self) { destination in
                switch destination {
                case .notes:
                    SavedMessagesView(
                        openSavedMessages: .constant(true),
                        showOptions: $navigationManager.chatListNotesShowOptions,
                        openSideBar: popToChatListRoot,
                        managesChatListOverlayState: false
                    )
                    .toolbar(.hidden, for: .navigationBar)

                case .mediaLibrary:
                    FilesView(
                        title: "Media library".localized,
                        showsHeader: true,
                        usesLeadingBackButton: true,
                        onClose: popToChatListRoot
                    )
                    .toolbar(.hidden, for: .navigationBar)
                }
            }
        }
        .background(Color.background)
        .onAppear {
            syncOverlayState(for: navigationPath)
        }
        .onChange(of: navigationPath) { _, path in
            syncOverlayState(for: path)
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

    @discardableResult
    private func dismissSearchKeyboardIfNeeded() -> Bool {
        guard isSearchFieldFocused else { return false }
        isSearchFieldFocused = false
        hideKeyboard()
        return true
    }

    private func syncOverlayState(for path: [ChatListDestination]) {
        navigationManager.syncChatListNestedNavigation(
            isNotesOpen: path.last == .notes,
            isMediaLibraryOpen: path.last == .mediaLibrary
        )
    }

    private func popToChatListRoot() {
        navigationManager.syncChatListNestedNavigation(isNotesOpen: false, isMediaLibraryOpen: false)
        withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
            navigationPath = []
        }
    }

    private var highlightedAction: ChatListDestination? {
        guard navigationPath.isEmpty else { return nil }
        return lastSelectedAction
    }

    private func closeChatList() {
        guard !dismissSearchKeyboardIfNeeded() else { return }
        lastSelectedAction = nil
        onTrailingHeaderButtonTap()
    }

    private func handleCreateChat() {
        guard !dismissSearchKeyboardIfNeeded() else { return }
        lastSelectedAction = nil
        onCreateChatButtonTap()
    }

    private func openNotes() {
        lastSelectedAction = .notes
        navigationManager.syncChatListNestedNavigation(isNotesOpen: true, isMediaLibraryOpen: false)
        navigationPath.append(.notes)
    }

    private func openMediaLibrary() {
        lastSelectedAction = .mediaLibrary
        navigationManager.syncChatListNestedNavigation(isNotesOpen: false, isMediaLibraryOpen: true)
        navigationPath.append(.mediaLibrary)
    }

    // MARK: - Main list layout

    private var fullListLayout: some View {
        VStack(spacing: 0) {
            ChatListHeaderView(onTrailingButtonTap: closeChatList)

            ScrollView {
                VStack(spacing: 16) {
                    actionsSection

                    if !visibleChats.isEmpty {
                        conversationsSection
                    } else if shouldShowEmptyState {
                        ChatListEmptyStateView(onStartChat: handleCreateChat)
                            .padding(.top, 32)
                            .padding(.bottom, 16)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)
            }
            .overlay {
                if isSearchFieldFocused {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissSearchKeyboardIfNeeded()
                        }
                }
            }
            .refreshable {
                if let userId = userViewModel.user?.id {
                    await chatViewModel.fetchChats(userId)
                }
            }

            ChatListBottomBar(
                searchText: $chatViewModel.searchText,
                onCreateChatTap: handleCreateChat,
                isSearchFieldFocused: $isSearchFieldFocused
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.background)
    }

    // MARK: - Actions section

    private var actionsSection: some View {
        VStack(spacing: 0) {
            actionRow(
                customIcon: Image(.sideBarNote),
                title: "Notes".localized,
                isActive: highlightedAction == .notes
            ) {
                openNotes()
            }

            actionRow(
                customIcon: Image(.sideBarLibrary),
                title: "Library".localized,
                isActive: highlightedAction == .mediaLibrary
            ) {
                openMediaLibrary()
            }
        }
        .padding(8)
        .background(chatListCardBackground)
    }

    private var conversationsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Image(.recentsChatList)
                    .font(.system(size: 16, weight: .medium))

                Text("RECENTS".localized)
                    .font(.system(size: 16, weight: .medium))
                    .lineSpacing(4)
                    .foregroundColor(Constants.ForegroundForegroundTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            VStack(spacing: 0) {
                ForEach(Array(visibleChats.enumerated()), id: \.element.id) { index, chat in
                    conversationListRow(chat, index: index, totalCount: visibleChats.count)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .background(chatListCardBackground)
    }

    private var chatListCardBackground: some View {
        RoundedRectangle(cornerRadius: 32)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .strokeBorder(Color.black.opacity(0.04), lineWidth: 1)
            )
    }

    @ViewBuilder
    private func actionRow(
        customIcon: Image,
        title: String,
        isActive: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        Button {
            guard !dismissSearchKeyboardIfNeeded() else { return }
            onTap()
        } label: {
            HStack(spacing: 8) {
                customIcon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color(hex: "#0A0A0A"))

                Text(title)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: "#0A0A0A"))

                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(
                Capsule().fill(isActive ? Color.black.opacity(0.04) : Color.clear)
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isActive)
    }

    // MARK: - Conversation row

    @ViewBuilder
    private func conversationListRow(_ chat: ChatData, index: Int, totalCount: Int) -> some View {
        let topic = (chat.topic ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let isLast = index == max(0, totalCount - 1)
        let isActiveChat = chat.id == chatViewModel.chat?.id

        ChatListRowView(
            topic: topic,
            isPinned: chatViewModel.isChatPinned(chat),
            isActive: isActiveChat,
            isLast: isLast,
            corners: rowCorners(for: index, totalCount: totalCount),
            onTap: {
                guard !dismissSearchKeyboardIfNeeded() else { return }
                lastSelectedAction = nil
                Task {
                    await chatViewModel.switchToChat(chat, skip: false)
                    summaryViewModel.isFetchingChatSummaries = false
                    navigationManager.navigate(to: .chat)
                    if shouldDismissOnChatSelection {
                        onTrailingHeaderButtonTap()
                    }
                }
            },
            isEmbeddedInCard: true,
            contextMenu: {
                EditChatView(
                    isPinned: chatViewModel.isChatPinned(chat),
                    onRename: {
                        isSearchFieldFocused = false
                        hideKeyboard()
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
        .allCorners
    }
}

// MARK: - Row view

private struct ChatListRowView<ContextMenuContent: View>: View {
    let topic: String
    let isPinned: Bool
    let isActive: Bool
    let isLast: Bool
    let corners: UIRectCorner
    let onTap: () -> Void
    var isEmbeddedInCard: Bool = false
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
        let rowContent = VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                Text(topic)
                    .lineLimit(1)
                    .font(.system(size: 16, weight: .regular))
                    .lineSpacing(4)
                    .foregroundStyle(Color(hex: "#0A0A0A"))
                    .frame(maxWidth: .infinity, alignment: .leading)

                if isPinned {
                    Image(.pinChat)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, isEmbeddedInCard ? 12 : 16)
            .padding(.vertical, isEmbeddedInCard ? 0 : 14)
            .frame(height: isEmbeddedInCard ? 48 : nil)
            .background {
                if isEmbeddedInCard {
                    Capsule().fill(isActive ? Color.black.opacity(0.04) : Color.clear)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isActive)
        }

        if isEmbeddedInCard {
            rowContent
        } else {
            rowContent
                .background(shape.fill(Color.white))
                .clipShape(shape)
                .compositingGroup()
        }
    }
}
