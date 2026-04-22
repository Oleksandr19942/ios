//
//  ChatInterface.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.04.2025.
//

import SwiftUI
import Amplify
import UIKit

struct ChatInterface: View {
    private static let chatListDismissFocusDelay: TimeInterval = 0.4
    private static let searchFocusDelay: TimeInterval = 0.1
    private static let headerTopPadding: CGFloat = 8

    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var noteViewModel: NoteViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @ObservedObject var chatViewModel: ChatViewModel
    @Binding var searchText: String
    @Binding var isSearchActive: Bool
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedDocumentURLs: [URL]
    @Binding var selectedImages: [UIImage]
    var isChatListPresented: Bool = false
    let selectedMainTab: ChatMainTab
    let onSelectMainTab: (ChatMainTab) -> Void
    let onLeadingHeaderButtonTap: () -> Void
    let onTrailingHeaderButtonTap: () -> Void
    let onCreateChatButtonTap: () -> Void
    let accountOverlayNamespace: Namespace.ID
    let accountOverlayHeroID: String
    
    @FocusState private var focusedField: ChatFocusField?
    @FocusState private var searchFieldIsFocused: Bool
    
    var isSavedMessages: Bool
    var isMessageInputExpanded: Bool = true
    var showsBottomInput: Bool = true
    var sendMessageAction: () async -> Void
    var showFileOptions: Bool
    var trailingAccessoryIcon: ImageResource? = nil
    var trailingAccessoryAction: (() -> Void)? = nil
    @State private var showScrollToBottomButton = false
    @State private var selectedResultIndex: Int? = nil
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    @State private var hasSetInitialFocus = false
    @State private var showRenamePopup = false
    @State private var showDeletePopup = false
    @State private var showFilesView = false
    @State private var pendingInitialBottomScrollChatId: String?
    @State private var initialBottomScrollSequence = 0
    @State private var isKeyboardHideTransitionInProgress = false
    @State private var isKeyboardShowTransitionInProgress = false
    @State private var isKeyboardVisible = false
    @State private var lastKeyboardShowAnimation: Animation = .easeOut(duration: 0.25)
    @State private var shouldShowMessageInput = false

    private var shouldShowInlineSearchBar: Bool {
        !isSavedMessages && isSearchActive
    }

    private var topContentInset: CGFloat {
        shouldShowInlineSearchBar ? 58 + Self.headerTopPadding : 50 + Self.headerTopPadding
    }

    private var filesSubtitle: String {
        let count = fileListViewModel.files.count
        return count == 0
            ? "files_empty_state".localized
            : String(format: "files_count".localized, count)
    }

    private var headerBackdropHeight: CGFloat {
        UIApplication.topSafeAreaInset + 132
    }
    
    private var chatMessagesBottomPadding: CGFloat {
        if isSavedMessages {
            return 0
        }

        if !showsBottomInput && isKeyboardVisible {
            return 92
        }

        return 46
    }
    
    private var popupBottomInset: CGFloat {
        guard !showsBottomInput else { return 0 }
        return 60
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    contentView(scrollViewProxy: scrollViewProxy)
                    .coordinateSpace(name: "scroll")
                    .overlay(alignment: .top) {
                        ZStack(alignment: .top) {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        stops: [
                                            .init(color: Constants.BackgroundBackgroundSecondary, location: 0.0),
                                            .init(color: Constants.BackgroundBackgroundSecondary.opacity(0.7), location: 0.4),
                                            .init(color: Constants.BackgroundBackgroundSecondary.opacity(0.0), location: 1.0)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: 120)
                                .ignoresSafeArea(edges: .top)
                            topOverlayView
                        }
                    }
                    .overlay(
                        Group {
                            if showScrollToBottomButton && !showFilesView {
                                ScrollToBottomButtonView(
                                    scrollAction: { scrollViewProxy.scrollTo("bottomSpacer", anchor: .bottom) },
                                    showScrollButton: true,
                                    isSearchActive: isSearchActive,
                                    isSelectingMessages: chatViewModel.isSelectingMessages,
                                    bottomPadding: isSavedMessages ? 20 : 60
                                )
                                }
                        }, alignment: .bottomTrailing
                    )
                    .overlay {
                        if showOptions {
                            Color.clear
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    showOptions = false
                                }
                        }
                    }
                    .onTapGesture {
                        self.hideKeyboard()
                    }
                    .safeAreaInset(edge: .bottom) {
                        VStack(spacing: 0) {
                            let orderedResultIds = orderedSearchResultIds()
                            SearchResultsFooter(
                                searchText: searchText,
                                resultsCount: orderedResultIds.count,
                                selectedResultIndex: $selectedResultIndex,
                                onPrevious: {
                                    selectedResultIndex = chatViewModel.previousSearchResultIndex(
                                        current: selectedResultIndex,
                                        resultsCount: orderedResultIds.count
                                    )
                                },
                                onNext: {
                                    selectedResultIndex = chatViewModel.nextSearchResultIndex(
                                        current: selectedResultIndex,
                                        resultsCount: orderedResultIds.count
                                    )
                                },
                                canGoPrevious: selectedResultIndex == nil
                                    ? !orderedResultIds.isEmpty
                                    : chatViewModel.canGoToPreviousSearchResult(selectedIndex: selectedResultIndex),
                                canGoNext: selectedResultIndex == nil
                                    ? !orderedResultIds.isEmpty
                                    : chatViewModel.canGoToNextSearchResult(
                                        selectedIndex: selectedResultIndex,
                                        resultsCount: orderedResultIds.count
                                    )
                            )
                            .contentShape(Rectangle())
                            
                            if showsBottomInput && !showFilesView && !isSearchActive && !chatViewModel.isSelectingMessages {
                                if shouldShowMessageInput {
                                    MessageInputView(
                                        messageText: $messageText,
                                        showOptions: $showOptions,
                                        isFilePickerPresented: $isFilePickerPresented,
                                        showPhotoPicker: $showPhotoPicker,
                                        selectedFiles: $selectedDocumentURLs,
                                        selectedImages: $selectedImages,
                                        focusedField: $focusedField,
                                        isSearchActive: isSearchActive,
                                        sendMessage: { await sendMessageAction() },
                                        showOptionsFileButton: showFileOptions,
                                        trailingAccessoryIcon: trailingAccessoryIcon,
                                        trailingAccessoryAction: trailingAccessoryAction,
                                        showToast: { message, type in
                                            toastMessage = message
                                            toastType = type
                                            withAnimation {
                                                isShowingToast = true
                                            }
                                        },
                                        isSavedMessages: isSavedMessages
                                    )
                                    .padding(.bottom, isKeyboardVisible ? 16 : 0)
                                    .transition(
                                        .asymmetric(
                                            insertion: .move(edge: .trailing)
                                                .combined(with: .opacity)
                                                .combined(with: .scale(scale: 0.92, anchor: .trailing)),
                                            removal: .move(edge: .trailing)
                                                .combined(with: .opacity)
                                        )
                                    )
                                }
                            }
                        }
                        .background(alignment: .bottom) {
                            if showsBottomInput {
                                BottomBackdropBlurView()
                            }
                        }
                    }
                    .task {
                        try? await Task.sleep(nanoseconds: 2000_000_000)
                        if focusedField == .message && !isKeyboardShowTransitionInProgress {
                            scrollAfterKeyboard(scrollViewProxy)
                        }
                    }
                    .onChange(of: focusedField) { state in
                        if state == .message, navigationManager.showAccountView {
                            withAnimation(.snappy(duration: 0.4, extraBounce: 0.05)) {
                                navigationManager.showAccountView = false
                            }
                        }

                        if state == .message && !isKeyboardShowTransitionInProgress {
                            withTransaction(Transaction(animation: nil)) {
                                scrollViewProxy.scrollTo("bottomSpacer", anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: chatViewModel.isCurrentChatWaitingForResponse) {
                        guard chatViewModel.isCurrentChatWaitingForResponse else { return }
                        scrollAfter(delay: 0.05) {
                            scrollViewProxy.scrollTo("shimmerLoading", anchor: .bottom)
                        }
                    }
                    .onChange(of: summeryViewModel.isFetchingChatSummaries) {
                        guard summeryViewModel.isFetchingChatSummaries else { return }
                        scrollAfter(delay: 0.05) {
                            scrollViewProxy.scrollTo("bottomSpacer", anchor: .bottom)
                        }
                    }
                    .onAppear {
                        pendingInitialBottomScrollChatId = chatViewModel.chat?.id

                        if !isSavedMessages {
                            scheduleInitialBottomScrollIfNeeded(proxy: scrollViewProxy)
                        }

                        if chatViewModel.scrollToBottomRequested {
                            scrollToBottomWhenRequested(proxy: scrollViewProxy)
                        }
                    }
                    .onChange(of: chatViewModel.chat?.id) { _, newChatId in
                        pendingInitialBottomScrollChatId = newChatId
                        initialBottomScrollSequence += 1
                        guard !isSavedMessages else { return }
                        scheduleInitialBottomScrollIfNeeded(proxy: scrollViewProxy)
                    }
                    .onChange(of: chatViewModel.messagesData.last?.id) { _, _ in
                        guard !isSavedMessages else { return }
                        scheduleInitialBottomScrollIfNeeded(proxy: scrollViewProxy)
                    }
                    .onChange(of: chatViewModel.isLoadingPagination) { _, isLoading in
                        guard !isSavedMessages, !isLoading else { return }
                        scheduleInitialBottomScrollIfNeeded(proxy: scrollViewProxy)
                    }
                    .onChange(of: isChatListPresented) { _, isPresented in
                        guard !isSavedMessages, !isPresented else { return }
                        scheduleInitialBottomScrollIfNeeded(proxy: scrollViewProxy)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index else { return }
                        guard let targetId = chatViewModel.searchResultScrollTargetId(
                            at: index,
                            isSavedMessages: isSavedMessages,
                            noteResults: noteViewModel.searchNoteResults
                        ) else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            scrollViewProxy.scrollTo(targetId, anchor: .center)
                        }
                        DispatchQueue.main.async {
                            withAnimation(.easeOut(duration: 0.2)) {
                                scrollViewProxy.scrollTo(targetId, anchor: .center)
                            }
                        }
                    }
                    .onChange(of: orderedSearchResultIds()) { orderedIds in
                        guard !searchText.isEmpty else {
                            selectedResultIndex = nil
                            return
                        }
                        guard !orderedIds.isEmpty else {
                            selectedResultIndex = nil
                            return
                        }
                        if let selectedResultIndex, selectedResultIndex >= orderedIds.count {
                            self.selectedResultIndex = nil
                        }
                    }
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
                        let keyboardIsHiding = isKeyboardHiding(notification: notification)
                        isKeyboardVisible = !keyboardIsHiding
                        guard !isSearchActive,
                              !chatViewModel.isSelectingMessages else {
                            return
                        }

                        if keyboardIsHiding {
                            isKeyboardShowTransitionInProgress = false
                            syncBottomScrollWithKeyboard(notification: notification, proxy: scrollViewProxy)
                        } else {
                            isKeyboardShowTransitionInProgress = true
                            if !showsBottomInput {
                                syncBottomScrollWithKeyboard(notification: notification, proxy: scrollViewProxy)
                            }
                            let duration = keyboardAnimationDuration(from: notification)
                            DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.05) {
                                isKeyboardShowTransitionInProgress = false
                            }
                        }
                    }
                }
            }
            .zIndex(10)
            if isSavedMessages && chatViewModel.savedItems.isEmpty {
                savedMessagesEmptyState
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .allowsHitTesting(false)
                    .ignoresSafeArea(.keyboard)
                    .zIndex(1)
            }
            if !isSavedMessages {
                if chatViewModel.messagesData.isEmpty {
                    EmptyStateChatView(isVisible: true)
                        .zIndex(1)
                }
            }
            
            ToastView(toast: Toast(message: toastMessage, type: toastType), isShowing: $isShowingToast)
                .padding(.top, 64)
                .onChange(of: isShowingToast) { _, newValue in
                    if newValue {
                        let delay: TimeInterval = toastType == .saved ? 3 : 2
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            withAnimation {
                                isShowingToast = false
                            }
                        }
                    }
                }

            ChatInterfaceExpandedPillOverlay(
                isShown: $chatViewModel.showMenu,
                isSavedMessages: isSavedMessages,
                chatTopic: chatViewModel.chat?.topic,
                userDisplayName: userViewModel.user?.displayableName ?? "",
                avatarImage: resolvedPillAvatarImage,
                initials: resolvedPillInitials,
                pinActionTitle: chatPinActionTitle,
                onSearchTap: {
                    dismissContextMenu {
                        hideKeyboard()
                        isSearchActive = true
                    }
                },
                onRenameTap: {
                    dismissContextMenu {
                        showRenamePopup = true
                    }
                },
                onPinConversationTap: {
                    dismissContextMenu {
                        guard let chat = chatViewModel.chat else { return }
                        chatViewModel.togglePinnedState(for: chat)
                    }
                },
                onShareTap: {
                    dismissContextMenu {
                        let messages = chatViewModel.messagesData
                        let topic = chatViewModel.chat?.topic
                        let userName = userViewModel.user?.displayableName
                        if let pdfURL = ChatConversationPdfExporter.export(
                            messages: messages,
                            chatTopic: topic,
                            userName: userName
                        ) {
                            ShareHelper.shareFileURL(pdfURL)
                        }
                    }
                },
                onDeleteTap: {
                    dismissContextMenu {
                        hideKeyboard()
                        showDeletePopup = true
                    }
                },
                onFilesTap: {
                    dismissContextMenu {
                        showFilesView = true
                    }
                }
            )
            .zIndex(20)

            RenamePopupOverlay(
                isShown: $showRenamePopup,
                selectedChat: chatViewModel.chat,
                chatViewModel: chatViewModel,
                usesManualKeyboardTracking: false,
                additionalBottomInset: popupBottomInset
            )
            .zIndex(100)

            DeletePopupOverlay(
                chatViewModel: chatViewModel,
                isShown: $showDeletePopup,
                selectedChat: chatViewModel.chat,
                userId: userViewModel.activeAccount?.id ?? userViewModel.user?.id,
                additionalBottomInset: popupBottomInset
            )
            .zIndex(100)
        }
        .onChange(of: isSearchActive) { _, isActive in
            guard !isSavedMessages else { return }

            if isActive {
                DispatchQueue.main.asyncAfter(deadline: .now() + Self.searchFocusDelay) {
                    searchFieldIsFocused = true
                }
            } else {
                searchFieldIsFocused = false
            }
        }
        .onAppear {
            syncMessageInputVisibility(animateOnAppear: false)
            if !showsBottomInput {
                withAnimation(.easeInOut(duration: 0.25)) {
                    navigationManager.isFilesPresentedInChat = showFilesView
                }
            }
        }
        .onChange(of: isMessageInputExpanded) { _, expanded in
            if expanded && !isSavedMessages {
                chatViewModel.showMenu = false
            }
            syncMessageInputVisibility(animateOnAppear: false)
        }
        .onChange(of: showFilesView) { _, isShown in
            guard !showsBottomInput else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                navigationManager.isFilesPresentedInChat = isShown
            }
        }
        .onDisappear {
            guard !showsBottomInput else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                navigationManager.isFilesPresentedInChat = false
            }
        }
    }

    private func syncMessageInputVisibility(animateOnAppear: Bool) {
        if !animateOnAppear {
            var transaction = Transaction()
            transaction.animation = nil
            withTransaction(transaction) {
                shouldShowMessageInput = isMessageInputExpanded
            }
            return
        }

        if isMessageInputExpanded {
            shouldShowMessageInput = false
            DispatchQueue.main.async {
                withAnimation(.easeInOut(duration: 0.28)) {
                    shouldShowMessageInput = true
                }
            }
        } else {
            withAnimation(.easeInOut(duration: 0.22)) {
                shouldShowMessageInput = false
            }
        }
    }

    @ViewBuilder
    private func contentView(scrollViewProxy: ScrollViewProxy) -> some View {
        ZStack {
            chatContentView(scrollViewProxy: scrollViewProxy)
                .opacity(showFilesView ? 0 : 1)
                .allowsHitTesting(!showFilesView)

            if showFilesView {
                filesContentView
            }
        }
    }

    private var filesContentView: some View {
        FilesView(
            topPadding: topContentInset,
            chatId: chatViewModel.chat?.id,
            title: "Files".localized,
            showsHeader: false,
            onClose: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showFilesView = false
                }
            }
        )
        .transition(.opacity)
    }

    private func chatContentView(scrollViewProxy: ScrollViewProxy) -> some View {
        ScrollView {
            Color.clear
                .frame(height: topContentInset)
            messagesListView(scrollViewProxy: scrollViewProxy)
            errorStateView
            loadingFooterView
            Color.clear
                .frame(height: chatMessagesBottomPadding)

            BottomSpacerTracker(id: "bottomSpacer") { contentMaxY in
                let scrollViewHeight = UIScreen.main.bounds.height
                let threshold: CGFloat = 100
                showScrollToBottomButton = contentMaxY > scrollViewHeight + threshold
            }
        }
        .transition(.opacity)
    }

    @ViewBuilder
    private func messagesListView(scrollViewProxy: ScrollViewProxy) -> some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            if isSavedMessages {
                ForEach(chatViewModel.savedItems, id: \.id) { item in
                    messageView(for: item, scrollProxy: scrollViewProxy)
                        .id(savedItemID(for: item))
                }
            } else {
                ForEach(chatViewModel.messagesData, id: \.id) { message in
                    messageView(for: message, scrollProxy: scrollViewProxy)
                        .id(message.id)
                }
            }
        }
    }

    private func savedItemID(for item: SavedItem) -> String {
        switch item {
        case .message(let message):
            return message.id
        case .note(let note):
            return note.id
        }
    }

    @ViewBuilder
    private var errorStateView: some View {
        if chatViewModel.showHTTPErrorView {
            ErrorsMessageView {
                Task {
                    await retryLastMessage()
                }
            } deleteMessage: {
                chatViewModel.deleteLastUserMessage()
            }
        } else if chatViewModel.showConnectionFailedView {
            ErrorsMessageView {
                Task {
                    await retryLastMessage()
                }
            } deleteMessage: {
                chatViewModel.deleteLastUserMessage()
            }
        } else if !networkMonitor.isConnected && chatViewModel.streamingAssistantMessageId == nil {
            ErrorsView(
                image: .connectionsFailed,
                title: "Connection failed".localized,
                subtitle: "You’re offline. Check your Internet connection.".localized
            )
            .onAppear {
                focusedField = nil
            }
        }
    }

    @ViewBuilder
    private var loadingFooterView: some View {
        if !isSavedMessages {
            HStack {
                if chatViewModel.isCurrentChatWaitingForResponse || summeryViewModel.isFetchingChatSummaries {
                    ShimmerTextView()
                        .frame(height: 40)
                        .id("shimmerLoading")
                }
                Spacer()
            }
            .padding(.leading, 8)
        }
    }

    @ViewBuilder
    private var topOverlayView: some View {
        if shouldShowInlineSearchBar && !showFilesView {
            VStack(spacing: 0) {
                Color.clear
                    .frame(height: Self.headerTopPadding)

                SearchBarView(
                    searchText: $searchText,
                    isSearching: .constant(false),
                    isSearchActive: $isSearchActive,
                    cornerRadius: 22
                )
                .focused($searchFieldIsFocused)
            }
        } else {
            ChatInterfaceHeaderView(
                selectedMainTab: selectedMainTab,
                onSelectMainTab: onSelectMainTab,
                onContextHeaderTap: {
                    hideKeyboard()
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.9)) {
                        chatViewModel.showMenu = true
                    }
                },
                onLeadingHeaderButtonTap: onLeadingHeaderButtonTap,
                onTrailingHeaderButtonTap: onTrailingHeaderButtonTap,
                onCreateChatButtonTap: onCreateChatButtonTap,
                onFilesBackTap: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showFilesView = false
                    }
                },
                isSavedMessages: isSavedMessages,
                messageCount: chatViewModel.messagesData.count,
                savedItemCount: chatViewModel.savedItems.count,
                chatTopic: chatViewModel.chat?.topic,
                filesSubtitle: filesSubtitle,
                user: userViewModel.user,
                activeAccount: userViewModel.activeAccount,
                accountOverlayNamespace: accountOverlayNamespace,
                accountOverlayHeroID: accountOverlayHeroID,
                isMenuShown: chatViewModel.showMenu,
                isShowingFiles: showFilesView
            )
        }
    }

    private var savedMessagesEmptyState: some View {
        EmptyStatePlaceholderView(
            imageName: "emptyStateNT",
            title: "your_private_space_title".localized,
            subtitle: "Save doctor's advice, questions, reminders, or other health information.".localized,
            buttonTitle: nil,
            onAdd: nil
        )
        .padding(.top, 90)
        .padding(.horizontal, 8)
    }

    private var resolvedPillAvatarImage: UIImage? {
        if let avatar = userViewModel.user?.avatar?.toImage() {
            return avatar
        }
        return userViewModel.activeAccount?.avatar?.toImage()
    }

    private var resolvedPillInitials: String {
        if let initials = userViewModel.user?.initials, !initials.isEmpty {
            return initials
        }
        return userViewModel.activeAccount?.initials ?? ""
    }

    private var chatPinActionTitle: String {
        guard let chat = chatViewModel.chat else {
            return "Pin conversation".localized
        }

        return chatViewModel.isChatPinned(chat)
            ? "Unpin conversation".localized
            : "Pin conversation".localized
    }

    private func dismissContextMenu(action: @escaping () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            chatViewModel.showMenu = false
        }
        action()
    }
    
    // MARK: - Message View
    @ViewBuilder
    private func messageView(for item: SavedItem, scrollProxy: ScrollViewProxy) -> some View {
        HStack {
            switch item {
            case .message(let message):
                if message.isUser {
                    userMessageView(for: message)
                } else {
                    assistantMessageView(for: message, scrollProxy: scrollProxy)
                }
            case .note(let note):
                userMessageView(for: note, scrollProxy: scrollProxy)
            }
        }
        .padding(.leading, 4)
        .padding(.trailing, 16)
    }
    
    @ViewBuilder
    private func messageView(for message: ChatDataMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack {
            if message.isUser {
                userMessageView(for: message)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            } else {
                assistantMessageView(for: message, scrollProxy: scrollProxy)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.leading, 4)
        .padding(.trailing, 16)
    }
    
    // MARK: - User Message View
    @ViewBuilder
    private func userMessageView(for message: ChatDataMessage) -> some View {
        HStack(alignment: .center) {
            MessageSelectionButton(message: message)
            Spacer()
            VStack(alignment: .trailing) {
                HighlightedText(
                    message: message.content ?? "",
                    messageId: message.id,
                    searchText: searchText,
                    isUser: true,
                    files: message.files,
                    medicalRecords: message.medicalRecords,
                    applyBackground: isSavedMessages ? false : true,
                    isSavedMessages: isSavedMessages,
                    showOptions: $showOptions
                )
                .cornerRadius(16)
                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                .contextMenu {
                    if isSavedMessages {
                        SavedMessagesContextMenu(
                            item: message,
                            onCopy: {
                                toastMessage = "Text copied.".localized
                                toastType = .copy
                                isShowingToast = true
                            },
                            onEdit: { editedMessage in
                                chatViewModel.startEditing(item: .message(message))
                            },
                            onRemove: { updatedMessage in
                                chatViewModel.removeBookmark(for: updatedMessage)
                                toastMessage = "Removed from saved".localized
                                toastType = .remove
                                isShowingToast = true
                            }
                        )
                    } else {
                        MessageContextMenuView(
                            message: message,
                            onCopy: {
                                toastMessage = "Text copied.".localized
                                toastType = .copy
                                isShowingToast = true
                            },
                            onSave: { updatedMessage in
                                let isBookmarked = updatedMessage.isBookmarked
                                toastMessage = isBookmarked
                                ? "Message removed.".localized
                                : "Message saved to Notes.".localized
                                toastType = isBookmarked ? .remove : .saved
                                isShowingToast = true
                                Task { @MainActor in
                                    if let userID = userViewModel.user?.id {
                                        let isSuccess: Bool
                                        if isBookmarked {
                                            isSuccess = await chatViewModel.removeBookmark(for: message, user: userID)
                                        } else {
                                            isSuccess = await chatViewModel.saveBookmark(for: message, user: userID)
                                        }

                                        if isSuccess {
                                            toastMessage = isBookmarked
                                            ? "Message removed.".localized
                                            : "Message saved to Notes.".localized
                                            toastType = isBookmarked ? .remove : .saved
                                        } else {
                                            toastMessage = isBookmarked
                                            ? "Failed to remove saved message.".localized
                                            : "Failed to save message.".localized
                                            toastType = .remove
                                            isShowingToast = true
                                        }
                                    }
                                }
                            }
                        )
                    }
                }
            }
            .padding(.leading, 40)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            self.hideKeyboard()
            if chatViewModel.isSelectingMessages {
                chatViewModel.toggleSelection(for: message)
            }
        }
        .padding(.leading, isSavedMessages ? 60 : 0)
        .padding(.top, 8)
    }
    
    // MARK: - Assistant Message View
    @ViewBuilder
    private func assistantMessageView(for message: ChatDataMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack(alignment: .center) {
            MessageSelectionButton(message: message)
                .padding(.trailing, -8)
            VStack(alignment: .leading) {
                HighlightedText(
                    message: message.content ?? "",messageId: message.id,
                    searchText: searchText,
                    isUser: false,
                    links: message.links,
                    applyBackground: false,
                    isSavedMessages: isSavedMessages,
                    summary: message.summary,
                    showOptions: $showOptions,
                    actions: message.actions,
                    showContextActions: chatViewModel.streamingAssistantMessageId != message.id,
                    isBookmarked: message.isBookmarked,
                    likeStatus: message.likeStatus ?? 0,
                    isTopPadding: true,
                    onCopy: {
                        UIPasteboard.general.string = message.content ?? ""
                        toastMessage = "Text copied.".localized
                        toastType = .copy
                        isShowingToast = true
                    },
                    onSave: {
                        if isSavedMessages {
                            chatViewModel.removeBookmark(for: message)
                            toastMessage = "Removed from saved".localized
                            toastType = .remove
                            isShowingToast = true
                        } else {
                            let isBookmarked = message.isBookmarked
                            toastMessage = isBookmarked
                            ? "Message removed.".localized
                            : "Message saved to Notes.".localized
                            toastType = isBookmarked ? .remove : .saved
                            isShowingToast = true
                            Task { @MainActor in
                                if let userID = userViewModel.user?.id {
                                    let isSuccess: Bool
                                    if isBookmarked {
                                        isSuccess = await chatViewModel.removeBookmark(for: message, user: userID)
                                    } else {
                                        isSuccess = await chatViewModel.saveBookmark(for: message, user: userID)
                                    }

                                    if isSuccess {
                                        toastMessage = isBookmarked
                                        ? "Message removed.".localized
                                        : "Message saved to Notes.".localized
                                        toastType = isBookmarked ? .remove : .saved
                                    } else {
                                        toastMessage = isBookmarked
                                        ? "Failed to remove saved message.".localized
                                        : "Failed to save message.".localized
                                        toastType = .remove
                                        isShowingToast = true
                                    }
                                }
                            }
                        }
                    },
                    onShare: {
                        if let summaryId = message.summary?.id {
                            Task {
                                if let fullSummary = try? await summeryViewModel.fetchSummeryById(summaryId) {
                                    let pdfURL = await MainActor.run {
                                        SoapSummaryPdfExporter.export(
                                            summary: fullSummary,
                                            summeryViewModel: summeryViewModel
                                        )
                                    }

                                    guard let pdfURL else { return }
                                    await MainActor.run {
                                        ShareHelper.shareFileURL(pdfURL)
                                    }
                                }
                            }
                            return
                        }
                        ShareHelper.shareText(message.content ?? "")
                    },
                    onLike: {
                        Task {
                            await chatViewModel.updateLike(for: message)
                        }
                        toastMessage = "Thank you for your feedback!".localized
                        toastType = .feedback
                        isShowingToast = true
                    },
                    onDislike: {
                        Task {
                            await chatViewModel.updateDislike(for: message)
                        }
                        toastMessage = "Thank you for your feedback!".localized
                        toastType = .feedbackNegative
                        isShowingToast = true
                    }
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture {
             self.hideKeyboard()
             if chatViewModel.isSelectingMessages {
                 chatViewModel.toggleSelection(for: message)
             }
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private func userMessageView(for note: Note, scrollProxy: ScrollViewProxy) -> some View {
        Spacer()
        VStack(alignment: .trailing) {
            if chatViewModel.addSavedMessageIsLoading,
               chatViewModel.lastSavedNoteId == note.id {
                CustomProgressView()
                    .padding(.top, 16)
            } else {
                HighlightedText(
                    message: note.content ?? "",
                    messageId: note.id,
                    searchText: searchText,
                    isUser: true,
                    files: note.files?.compactMap { file in
                        guard let file = file else { return nil }
                        return CustomDataFilesType(
                            fileId: file.fileId,
                            link: file.link,
                            name: file.name,
                            thumbnail: file.thumbnail,
                            avatar: file.avatar,
                            type: file.type,
                            informationType: file.informationType,
                            structuredInformation: file.structuredInformation,
                            description: file.description
                        )
                    },
                    applyBackground: isSavedMessages ? false : true,
                    isSavedMessages: isSavedMessages,
                    showOptions: $showOptions
                )
                .background(isSavedMessages ? Color.black.opacity(0.04)  : nil)
                .cornerRadius(16)
                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                .contextMenu {
                    SavedMessagesContextMenu(
                        item: note,
                        onCopy: {
                            toastMessage = "Text copied.".localized
                            toastType = .copy
                            isShowingToast = true
                        },
                        onEdit: { note in
                            chatViewModel.startEditing(item: .note(note))
                        },
                        onRemove: { note in
                            Task { await chatViewModel.removeNote(note) }
                            toastMessage = "Removed from saved".localized
                            toastType = .remove
                            isShowingToast = true
                        }
                    )
                }
            }
        }
        .padding(.leading, isSavedMessages ? 60 : 0)
        .padding(.top, 8)
    }
    
    private func retryLastMessage() async {
        guard let chatId = chatViewModel.chat?.id,
              let userId = userViewModel.user?.id,
              let messageToRetry = chatViewModel.messagesData.last(where: { $0.isUser }) else {
            return
        }
        
        await MainActor.run {
            chatViewModel.showHTTPErrorView = false
            chatViewModel.showConnectionFailedView = false
        }
        
        let filesToSend: [String]? = messageToRetry.files?.compactMap { $0.link }
        
        await chatViewModel.sendMessageStream(
            chatId: chatId,
            message: messageToRetry.content,
            userId: userId,
            files: filesToSend,
            medicalRecords: messageToRetry.medicalRecords,
            originalId: messageToRetry.originalId
        )
    }

    func scrollToBottom(_ proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            proxy.scrollTo("bottomSpacer", anchor: .bottom)
        }
    }
    
    func scrollAfterKeyboard(_ proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            scrollToBottom(proxy)
        }
    }
    
    func scrollAfter(delay: Double, _ action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            action()
        }
    }

    private func scrollToBottomWhenRequested(proxy: ScrollViewProxy) {
        scrollAfter(delay: 0.5) {
            proxy.scrollTo("bottomSpacer", anchor: .bottom)
            Task { @MainActor in
                chatViewModel.scrollToBottomRequested = false
            }
        }
    }
    
    private func scheduleInitialBottomScrollIfNeeded(proxy: ScrollViewProxy) {
        guard !isSearchActive,
              !chatViewModel.isSelectingMessages,
              let currentChatId = chatViewModel.chat?.id,
              pendingInitialBottomScrollChatId == currentChatId,
              !chatViewModel.messagesData.isEmpty,
              chatViewModel.messagesData.last?.chatId == currentChatId else {
            return
        }

        initialBottomScrollSequence += 1
        let sequence = initialBottomScrollSequence
        let retryDelays: [Double] = [0.05, 0.2, 0.45]

        for delay in retryDelays {
            scrollAfter(delay: delay) {
                guard pendingInitialBottomScrollChatId == currentChatId,
                      initialBottomScrollSequence == sequence else {
                    return
                }

                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo("bottomSpacer", anchor: .bottom)
                }
            }
        }

        scrollAfter(delay: 0.75) {
            guard pendingInitialBottomScrollChatId == currentChatId,
                  initialBottomScrollSequence == sequence else {
                return
            }

            pendingInitialBottomScrollChatId = nil
        }
    }

    private func orderedSearchResultIds() -> [String] {
        if isSavedMessages {
            return chatViewModel.orderedSavedSearchResultIds(noteResults: noteViewModel.searchNoteResults)
        }

        return chatViewModel.orderedSearchResultIds()
    }

    private func syncBottomScrollWithKeyboard(notification: Notification, proxy: ScrollViewProxy) {
        let keyboardIsHiding = isKeyboardHiding(notification: notification)
        let animation = keyboardAnimation(from: notification)
        let duration = keyboardAnimationDuration(from: notification)

        if keyboardIsHiding {
            isKeyboardHideTransitionInProgress = true
            withAnimation(animation) {
                proxy.scrollTo("bottomSpacer", anchor: .bottom)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.01) {
                withTransaction(Transaction(animation: nil)) {
                    proxy.scrollTo("bottomSpacer", anchor: .bottom)
                }
                isKeyboardHideTransitionInProgress = false
            }
            return
        }

        withAnimation(animation) {
            proxy.scrollTo("bottomSpacer", anchor: .bottom)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            withAnimation(animation) {
                proxy.scrollTo("bottomSpacer", anchor: .bottom)
            }
        }
    }

    private func keyboardAnimation(from notification: Notification) -> Animation {
        let userInfo = notification.userInfo ?? [:]
        let duration = keyboardAnimationDuration(from: notification)
        let curveRaw = (userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? Int) ?? UIView.AnimationCurve.easeInOut.rawValue
        let curve = UIView.AnimationCurve(rawValue: curveRaw) ?? .easeInOut

        switch curve {
        case .easeIn:
            return .easeIn(duration: duration)
        case .easeOut:
            return .easeOut(duration: duration)
        case .linear:
            return .linear(duration: duration)
        case .easeInOut:
            return .easeInOut(duration: duration)
        @unknown default:
            return .easeInOut(duration: duration)
        }
    }

    private func keyboardAnimationDuration(from notification: Notification) -> Double {
        (notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double) ?? 0.25
    }

    private func isKeyboardHiding(notification: Notification) -> Bool {
        guard let endFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return false
        }

        return endFrame.minY >= UIScreen.main.bounds.height - 1
    }

}
