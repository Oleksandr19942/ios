//
//  ChatInterface.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.04.2025.
//

import SwiftUI
import Amplify

struct ChatInterface: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var noteViewModel: NoteViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @ObservedObject var chatViewModel: ChatViewModel
    @Binding var searchText: String
    var isSearchActive: Bool
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedDocumentURLs: [URL]
    @Binding var selectedImages: [UIImage]
    
    @FocusState private var focusedField: ChatFocusField?
    
    var isSavedMessages: Bool
    var sendMessageAction: () async -> Void
    var showFileOptions: Bool
    @State private var showScrollToBottomButton = false
    @State private var selectedResultIndex: Int? = nil
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    @State private var hasSetInitialFocus = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if !isSavedMessages && chatViewModel.isLoadingPagination {
                            CustomProgressView()
                        }
                        if isSavedMessages {
                            ForEach(chatViewModel.savedItems, id: \.id) { item in
                                messageView(for: item, scrollProxy: scrollViewProxy)
                                    .id({
                                        switch item {
                                        case .message(let message):
                                            return message.id
                                        case .note(let note):
                                            return note.id
                                        }
                                    }())
                            }
                        } else {
                            ForEach(chatViewModel.messagesData, id: \.id) { message in
                                messageView(for: message, scrollProxy: scrollViewProxy)
                                    .id(message.id)
                            }
                        }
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
                        } else if !networkMonitor.isConnected && !chatViewModel.isSendingMessage {
                            ErrorsView(
                                image: .connectionsFailed,
                                title: "Connection failed".localized,
                                subtitle: "You’re offline. Check your Internet connection.".localized
                            )
                            .onAppear {
                                focusedField = nil
                            }
                        }
                        if !isSavedMessages {
                            HStack {
                                if chatViewModel.isLoadingMessages || summeryViewModel.isFetchingChatSummaries {
                                    ShimmerTextView(isSendingMessage: $chatViewModel.isSendingMessage)
                                        .frame(height: 40)
                                        .id("shimmerLoading")
                                }
                                Spacer()
                            }
                            .padding(.leading, 8)
                        }
                        BottomSpacerTracker(id: "bottomSpacer") { contentMaxY in
                            let scrollViewHeight = UIScreen.main.bounds.height
                            let threshold: CGFloat = 100
                            showScrollToBottomButton = contentMaxY > scrollViewHeight + threshold
                        }
                    }
                    .overlay(
                        Group {
                            if showScrollToBottomButton {
                                ScrollToBottomButtonView(
                                    scrollAction: { scrollViewProxy.scrollTo("bottomSpacer", anchor: .bottom) },
                                    showScrollButton: true,
                                    isSearchActive: isSearchActive,
                                    isSelectingMessages: chatViewModel.isSelectingMessages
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
                    .task {
                        try? await Task.sleep(nanoseconds: 2000_000_000)
                        if focusedField == .message {
                            scrollAfterKeyboard(scrollViewProxy)
                        }
                    }
                    .onChange(of: focusedField) { state in
                        if state == .message {
                            withAnimation(.easeOut(duration: 0.25)) {
                                scrollAfterKeyboard(scrollViewProxy)
                            }
                        }
                    }
                    .onChange(of: chatViewModel.isLoadingMessages) {
                        guard chatViewModel.isSendingMessage else { return }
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
                        if chatViewModel.scrollToBottomRequested {
                            scrollToBottomWhenRequested(proxy: scrollViewProxy)
                        }
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index else { return }
                        guard let targetId = chatViewModel.searchResultScrollTargetId(
                            at: index,
                            isSavedMessages: isSavedMessages,
                            noteResults: noteViewModel.searchNoteResults
                        ) else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            scrollViewProxy.scrollTo(targetId, anchor: .top)
                        }
                        DispatchQueue.main.async {
                            withAnimation(.easeOut(duration: 0.2)) {
                                scrollViewProxy.scrollTo(targetId, anchor: .top)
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
                        
                        if !isSearchActive && !chatViewModel.isSelectingMessages {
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
                                showToast: { message, type in
                                    toastMessage = message
                                    toastType = type
                                    withAnimation {
                                        isShowingToast = true
                                    }
                                },
                                isSavedMessages: isSavedMessages
                            )
                            .onChange(of: chatViewModel.isLoadingPagination) {
                                updateFocus()
                            }
                            .onChange(of: chatViewModel.showMenu) {
                                guard !navigationManager.showAccountView else { return }
                                updateFocus()
                            }
                            .onChange(of: navigationManager.showAccountView) { isShown in
                                if isShown {
                                    focusedField = nil
                                    return
                                }
                                guard !isSavedMessages, !isSearchActive, !chatViewModel.showMenu else { return }
                                updateFocus()
                            }
                        }
                    }
                }
            }
            
            if !isSavedMessages {
                if chatViewModel.messagesData.isEmpty {
                    EmptyStateChatView(isVisible: true)
                }
            }
            
            ToastView(toast: Toast(message: toastMessage, type: toastType), isShowing: $isShowingToast)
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
        }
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
                .background(isSavedMessages ? Color(hex: "EBF5FF") : nil)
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
                    showContextActions: !(chatViewModel.isSendingMessage && chatViewModel.messagesData.last?.id == message.id),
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
                .background(isSavedMessages ? Color(hex: "EBF5FF") : nil)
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
              let messageToRetry = chatViewModel.messagesData.last else {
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

    private func updateFocus() {
        if chatViewModel.showMenu || chatViewModel.isLoadingFirstMessages {
            focusedField = nil
            return
        }

        if chatViewModel.messagesData.isEmpty {
            Task { @MainActor in
                focusedField = .message
            }
            return
        }

        if !hasSetInitialFocus {
            Task { @MainActor in
                focusedField = .message
                hasSetInitialFocus = true
            }
            return
        }

        Task { @MainActor in
            focusedField = .message
        }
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

    private func orderedSearchResultIds() -> [String] {
        if isSavedMessages {
            return chatViewModel.orderedSavedSearchResultIds(noteResults: noteViewModel.searchNoteResults)
        }

        return chatViewModel.orderedSearchResultIds()
    }
}
