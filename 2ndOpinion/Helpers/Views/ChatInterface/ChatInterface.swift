//
//  ChatInterface.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.04.2025.
//

import SwiftUI
import Amplify

struct ChatInterface: View {
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @ObservedObject var chatViewModel: ChatViewModel
    @Binding var searchText: String
    var isSearchActive: Bool
    @Binding var messageText: String
    @Binding var showOptions: Bool
    @Binding var isFilePickerPresented: Bool
    @Binding var showPhotoPicker: Bool
    @Binding var selectedDocumentURLs: [URL]
    @Binding var selectedImages: [UIImage]
    @FocusState private var focuseField1: Bool
    @Binding var isAnimating: Bool

    var messages: [ChatMessage]
    var savedItems: [SavedItem]
    var isSavedMessages: Bool
    var sendMessageAction: () async -> Void
    var showFileOptions: Bool
    
    @State private var showScrollButton = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var selectedResultIndex: Int? = nil
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    @State private var isRefreshing = false
    @State private var isDraggingDown = false
    @State private var isLastMessageVisible = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if !isSavedMessages && chatViewModel.isLoadingPagination {
                            CustomProgressView()
                                .padding()
                        }
                        ScrollOffsetView(offset: $scrollOffset)
                            .frame(height: 0)
                        LazyVStack {
                            if isSavedMessages {
                                ForEach(savedItems, id: \.id) { item in
                                    messageView(for: item, scrollProxy: scrollViewProxy)
                                }
                            } else {
                                ForEach(messages, id: \.id) { message in
                                    messageView(for: message, scrollProxy: scrollViewProxy)
                                }
                            }
                            Color.clear
                                 .frame(height: 1)
                                 .id("BOTTOM")
                        }
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onChange(of: geometry.frame(in: .global).maxY) { maxY in
                                        let screenHeight = UIScreen.main.bounds.height
                                        showScrollButton = maxY > screenHeight
                                    }
                            }
                        )
                        if !isSavedMessages && isRefreshing {
                            CustomProgressView()
                                .padding()
                                .id("refreshIndicator")
                        }
                        if !isSavedMessages && (chatViewModel.isLoadingMessages || chatViewModel.isLoadingFirstMessages || summeryViewModel.isLoading) {
                            HStack {
                                CustomProgressView()
                                    .padding()
                                Spacer()
                            }
                            .padding(.leading, 8)
                            .id("loadingIndicator")
                        }
                    }
                    .defaultScrollAnchor(.bottom)
                    .onTapGesture {
                        self.hideKeyboard()
                        showOptions = false
                    }
                    .onChange(of: messages.count) { _ in
                        guard !isSavedMessages else { return }

                        if isLastMessageVisible {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                withAnimation {
                                    scrollViewProxy.scrollTo("BOTTOM", anchor: .bottom)
                                }
                            }
                        }
                    }

                    .onChange(of: chatViewModel.isLoadingMessages) { _ in
                        guard !isSavedMessages else { return }

                        if chatViewModel.isLoadingMessages {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                                withAnimation {
                                    scrollViewProxy.scrollTo("loadingIndicator", anchor: .center)
                                }
                            }
                        }
                    }
                    .onChange(of: scrollOffset) { newValue in
                        if !isSavedMessages {
                            handleScroll(newOffset: newValue)
                        }
                    }
                    .onChange(of: isDraggingDown) { newValue in
                        if newValue && isLastMessageVisible && !isRefreshing && !isSavedMessages {
                            isRefreshing = true
                            Task {
                                if let chatId = chatViewModel.chat?.id {
                                    await chatViewModel.fetchMessagesForChat(chatId: chatId)
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                    isRefreshing = false
                                }
                            }
                        }
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index, !messages.isEmpty else { return }
                        let result = messages[index]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                scrollViewProxy.scrollTo(result.id, anchor: .top)
                            }
                        }
                    }
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                if value.translation.height < -10 && !isSavedMessages {
                                    isDraggingDown = true
                                }
                            }
                            .onEnded { _ in
                                isDraggingDown = false
                            }
                    )
                    .overlay(
                        ScrollToBottomButtonView(
                            scrollAction: {
                                withAnimation {
                                    if isSavedMessages {
                                        if let lastId = savedItems.last?.id {
                                            scrollViewProxy.scrollTo(lastId, anchor: .bottom)
                                        }
                                    } else {
                                        if let lastId = messages.last?.id {
                                            scrollViewProxy.scrollTo(lastId, anchor: .bottom)
                                        }
                                    }
                                }
                                showScrollButton = false
                            },
                            showScrollButton: showScrollButton,
                            isSearchActive: isSearchActive
                        ),
                        alignment: .bottom
                    )
                }
                VStack(spacing: 0) {
                    SearchResultsFooter(
                        searchText: searchText,
                        searchResults: chatViewModel.searchResults,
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
                            isFocused: $focuseField1,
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
                            }
                        )
                    }
                    SummariesBottomBar(onButtonTap: {
                        Task {
                            do {
                                withAnimation {
                                    chatViewModel.isSelectingMessages = false
                                }
                                if let chatId = chatViewModel.chat?.id {
                                    let selectedIDs = chatViewModel.selectedMessageIDs
                                    try await summeryViewModel.fetchSummeryInChat(chatId: chatId, messagesId: selectedIDs)
                                    await chatViewModel.fetchMessagesForChat(chatId: chatId)
                                }
                                chatViewModel.selectedMessageIDs.removeAll()
                            } catch {
                                print("❌ Summary fetch failed:", error.localizedDescription)
                            }
                        }
                    })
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
                if let isUser = message.isUser, isUser {
                    userMessageView(for: message)
                } else {
                    assistantMessageView(for: message, scrollProxy: scrollProxy)
                }
            case .note(let note):
                userMessageView(for: note, scrollProxy: scrollProxy)
            }
        }
        .id(item.id)
        .padding(.leading, 8)
        .padding(.trailing, 16)
    }
    
    @ViewBuilder
    private func messageView(for message: ChatMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack {
            if let isUser = message.isUser, isUser {
                userMessageView(for: message)
            } else {
                assistantMessageView(for: message, scrollProxy: scrollProxy)
            }
        }
        .id(message.id)
        .padding(.leading, 8)
        .padding(.trailing, 16)
    }
    
    // MARK: - User Message View
    @ViewBuilder
    private func userMessageView(for message: ChatMessage) -> some View {
        HStack(alignment: .center) {
            MessageSelectionButton(message: message)
            Spacer()
            VStack(alignment: .trailing) {
                HighlightedText(
                    message: message.content ?? "",
                    messageId: "", searchText: searchText,
                    isUser: true,
                    isLastMessage: false,
                    files: message.files,
                    links: [],
                    medicalRecords: message.medicalRecords,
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
                                chatViewModel.updateBookmark(for: updatedMessage)
                                toastMessage = (updatedMessage.isBookmarked ?? false)
                                    ? "Message removed.".localized
                                    : "Message saved.".localized
                                toastType = .saved
                                isShowingToast = true
                            },
                            onLikeToggle: { updatedMessage in
                                chatViewModel.updateLike(for: updatedMessage)
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedback
                                isShowingToast = true
                            },
                            onDislikeToggle: { updatedMessage in
                                chatViewModel.updateDislike(for: updatedMessage)
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedbackNegative
                                isShowingToast = true
                            },
                            showLikeDislikeButtons: true,
                            onSelectMessage: {
                                chatViewModel.isSelectingMessages = true
                                chatViewModel.toggleSelection(for: message)
                            }
                        )
                    }
                }
                MessageStatusBarView(message: message, showSavedText: !isSavedMessages)
            }
        }
        .padding(.leading, isSavedMessages ? 60 : 0)
        .padding(.top, 8)
    }
    
    // MARK: - Assistant Message View
    @ViewBuilder
    private func assistantMessageView(for message: ChatMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack(alignment: .center) {
            MessageSelectionButton(message: message)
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
                                chatViewModel.updateBookmark(for: updatedMessage)
                                toastMessage = (updatedMessage.isBookmarked ?? false)
                                    ? "Message removed.".localized
                                    : "Message saved.".localized
                                toastType = .saved
                                isShowingToast = true
                            },
                            onLikeToggle: { updatedMessage in
                                chatViewModel.updateLike(for: updatedMessage)
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedback
                                isShowingToast = true
                            },
                            onDislikeToggle: { updatedMessage in
                                chatViewModel.updateDislike(for: updatedMessage)
                                toastMessage = "Thank you for your feedback!".localized
                                toastType = .feedbackNegative
                                isShowingToast = true
                            },
                            showLikeDislikeButtons: true,
                            onSelectMessage: {
                                chatViewModel.isSelectingMessages = true
                                chatViewModel.toggleSelection(for: message)
                            }
                        )
                    }
                }
                MessageStatusBarView(message: message, showSavedText: !isSavedMessages)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.trailing, 40)
        .padding(.top, 8)
    }
    
    // MARK: - User Message View for Note
    @ViewBuilder
    private func userMessageView(for note: Note, scrollProxy: ScrollViewProxy) -> some View {
        Spacer()
        VStack(alignment: .trailing) {
            HighlightedText(
                message: note.content ?? "",messageId: "",
                searchText: searchText,
                isUser: true,
                isLastMessage: false,
                files: [],
                links: [],
                medicalRecords: [],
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
    
    // MARK: - Helper Functions
    private func handleScroll(newOffset: CGFloat) {
        if newOffset < 10 && previousScrollOffset > newOffset {
            triggerPaginationIfNeeded()
        }
        previousScrollOffset = newOffset
    }
    
    private func triggerPaginationIfNeeded() {
        guard !chatViewModel.isLoadingPagination, chatViewModel.nextToken != nil else { return }
        
        Task {
            await chatViewModel.fetchMessagesForChat(
                chatId: chatViewModel.chat?.id ?? "",
                nextToken: chatViewModel.nextToken
            )
        }
    }
    
    private func scrollToIndicator(_ scrollViewProxy: ScrollViewProxy) {
        if chatViewModel.isLoadingMessages {
            withAnimation {
                scrollViewProxy.scrollTo("loadingIndicator", anchor: .center)
            }
        } else if let lastMessage = messages.last {
            withAnimation {
                scrollViewProxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}
