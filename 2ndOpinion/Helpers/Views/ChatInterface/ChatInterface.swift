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
    @Binding var isAnimating: Bool
    
    @FocusState private var focusedField: ChatFocusField?
    
    var messages: [ChatDataMessage]
    var savedItems: [SavedItem]
    var isSavedMessages: Bool
    var sendMessageAction: () async -> Void
    var showFileOptions: Bool
    @State private var showScrollToBottomButton = false
    @State private var selectedResultIndex: Int? = nil
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if !isSavedMessages && chatViewModel.isLoadingPagination {
                            CustomProgressView()
                                .padding()
                        }
                        if isSavedMessages {
                            ForEach(savedItems, id: \.id) { item in
                                messageView(for: item, scrollProxy: scrollViewProxy)
                            }
                        } else {
                            ForEach(messages, id: \.id) { message in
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
                    .onTapGesture {
                        self.hideKeyboard()
                        showOptions = false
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
                            scrollViewProxy.scrollTo("shimmerLoading", anchor: .center)
                        }
                    }
                    .onChange(of: summeryViewModel.isFetchingChatSummaries) {
                        guard summeryViewModel.isFetchingChatSummaries else { return }
                        scrollAfter(delay: 0.05) {
                            scrollViewProxy.scrollTo("shimmerLoading", anchor: .center)
                        }
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index else { return }
                        let results: [SearchResultIdentifiable] = isSavedMessages
                        ? noteViewModel.searchNoteResults
                        : chatViewModel.searchResults
                        guard index < results.count else { return }
                        let result = results[index]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            scrollViewProxy.scrollTo(result.idForScroll, anchor: .top)
                        }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 0) {
                        SearchResultsFooter(
                            searchText: searchText,
                            resultsCount: isSavedMessages
                            ? noteViewModel.searchNoteResults.count
                            : chatViewModel.searchResults.count,
                            selectedResultIndex: $selectedResultIndex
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
                                isAnimating: isAnimating,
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
                                updateFocus()
                            }
                        }
                    }
                }
            }
            
            if !isSavedMessages {
                if messages.isEmpty {
                    EmptyStateChatView(isVisible: true)
                }
            }
            
            ToastView(toast: Toast(message: toastMessage, type: toastType), isShowing: $isShowingToast)
                .onChange(of: isShowingToast) { newValue in
                    if newValue {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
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
                    isLastMessage: false,
                    files: message.files,
                    links: [],
                    medicalRecords: message.medicalRecords, onAnimationComplete: {},
                    applyBackground: isSavedMessages ? false : true,
                    isSavedMessages: isSavedMessages,
                    summary: nil,
                    isAnimating: $isAnimating,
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
                            onRemove: { updatedMessage in
                                chatViewModel.updateBookmarkSave(for: updatedMessage)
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
                            onBookmarkToggle: { updatedMessage in
                                Task {
                                    if let userID = userViewModel.user?.id {
                                        await chatViewModel.updateBookmark(for: message, user: userID)
                                    }
                                }
                                toastMessage = (updatedMessage.isBookmarked)
                                ? "Message removed.".localized
                                : "Message saved.".localized
                                toastType = .saved
                                isShowingToast = true
                            },
                            onLikeToggle: { updatedMessage in
                                Task {
                                    await chatViewModel.updateLike(for: updatedMessage)
                                }
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedback
                                isShowingToast = true
                            },
                            onDislikeToggle: { updatedMessage in
                                Task {
                                    await chatViewModel.updateDislike(for: updatedMessage)
                                }
                                
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedbackNegative
                                isShowingToast = true
                            },
                            showLikeDislikeButtons: true,
                            onSelectMessage: {
                                chatViewModel.isSelectingMessages = true
                            }
                        )
                    }
                }
                MessageStatusBarView(message: message, showSavedText: !isSavedMessages)
            }
            .padding(.leading, 40)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            showOptions = false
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
                    isLastMessage: messages.last?.id == message.id,
                    files: [],
                    links: message.links,
                    medicalRecords: [],
                    onAnimationComplete: {
                        if !isSavedMessages {
                            chatViewModel.onAnimationComplete?()
                        }
                    },
                    applyBackground: false,
                    isSavedMessages: isSavedMessages,
                    summary: message.summary,
                    isAnimating: $isAnimating,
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
                            onRemove: { updatedMessage in
                                chatViewModel.updateBookmarkSave(for: updatedMessage)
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
                            onBookmarkToggle: { updatedMessage in
                                Task {
                                    if let userID = userViewModel.user?.id {
                                        await chatViewModel.updateBookmark(for: message, user: userID)
                                    }
                                }
                                toastMessage = (updatedMessage.isBookmarked)
                                ? "Message removed.".localized
                                : "Message saved.".localized
                                toastType = .saved
                                isShowingToast = true
                            },
                            onLikeToggle: { updatedMessage in
                                Task {
                                    await chatViewModel.updateLike(for: updatedMessage)
                                }
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedback
                                isShowingToast = true
                            },
                            onDislikeToggle: { updatedMessage in
                                Task {
                                    await chatViewModel.updateDislike(for: updatedMessage)
                                }
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedbackNegative
                                isShowingToast = true
                            },
                            showLikeDislikeButtons: true,
                            onSelectMessage: {
                                chatViewModel.isSelectingMessages = true
                            }
                        )
                    }
                }
                MessageStatusBarView(message: message, showSavedText: !isSavedMessages)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            showOptions = false
            self.hideKeyboard()
            if chatViewModel.isSelectingMessages {
                chatViewModel.toggleSelection(for: message)
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - User Message View for Note
    @ViewBuilder
    private func userMessageView(for note: Note, scrollProxy: ScrollViewProxy) -> some View {
        Spacer()
        VStack(alignment: .trailing) {
            HighlightedText(
                message: note.content ?? "", messageId: note.id,
                searchText: searchText,
                isUser: true,
                isLastMessage: false,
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
                links: [],
                medicalRecords: [], onAnimationComplete: {},
                applyBackground: isSavedMessages ? false : true,
                isSavedMessages: isSavedMessages,
                summary: nil,
                isAnimating: $isAnimating,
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
                    onRemove: { note in
                        Task {
                            await chatViewModel.removeNote(note)
                        }
                        toastMessage = "Removed from saved".localized
                        toastType = .remove
                        isShowingToast = true
                    }
                )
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
        
        await chatViewModel.sendMessage(
            chatId: chatId,
            message: messageToRetry.content,
            userId: userId,
            files: filesToSend,
            medicalRecords: messageToRetry.medicalRecords,
            originalId: messageToRetry.originalId
        )
    }
    
    private func updateFocus() {
        if chatViewModel.showMenu {
            focusedField = nil
        } else if chatViewModel.isLoadingPagination {
            Task { @MainActor in
                focusedField = .message
            }
        } else if chatViewModel.isLoadingFirstMessages {
            focusedField = nil
        } else if chatViewModel.messagesData.isEmpty {
            Task { @MainActor in
                focusedField = .message
            }
        } else {
            Task { @MainActor in
                focusedField = .message
            }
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
}
