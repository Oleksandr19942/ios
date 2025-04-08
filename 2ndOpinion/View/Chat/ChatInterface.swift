//
//  ChatInterface.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 08.04.2025.
//

import SwiftUI
import Amplify

struct ChatInterface: View {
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
    
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var showScrollButton = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var selectedResultIndex: Int? = nil
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if chatViewModel.isLoadingPagination {
                            CustomProgressView()
                                .padding()
                        }
                        ScrollOffsetView(offset: $scrollOffset)
                            .frame(height: 0)
                        VStack {
                            ForEach(chatViewModel.messages, id: \.id) { message in
                                messageView(for: message, scrollProxy: scrollViewProxy)
                            }
                        }
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onChange(of: geometry.frame(in: .global).maxY) { maxY in
                                        let screenHeight = UIScreen.main.bounds.height
                                        if maxY <= screenHeight {
                                            showScrollButton = false
                                        } else {
                                            showScrollButton = true
                                        }
                                    }
                            }
                        )
                        if chatViewModel.isLoadingMessages || chatViewModel.isLoadingFirstMessages {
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
                    .onChange(of: chatViewModel.isLoadingMessages) {
                        scrollToIndicator(scrollViewProxy)
                    }
                    .onChange(of: scrollOffset) { newValue in
                        handleScroll(newOffset: newValue)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index, !chatViewModel.messages.isEmpty else { return }
                        let result = chatViewModel.messages[index]
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                scrollViewProxy.scrollTo(result.id, anchor: .top)
                            }
                        }
                    }
                    .overlay(
                        ScrollToBottomButtonView(
                            scrollAction: {
                                scrollViewProxy.scrollTo(chatViewModel.messages.last?.id, anchor: .bottom)
                                showScrollButton = false
                            },
                            showScrollButton: showScrollButton,
                            isSearchActive: isSearchActive
                        ),
                        alignment: .bottomTrailing
                    )
                }
                VStack(spacing: 0) {
                    SearchResultsFooter(
                        searchText: searchText,
                        searchResults: chatViewModel.searchResults,
                        selectedResultIndex: $selectedResultIndex
                    )
                    .contentShape(Rectangle())
                    
                    if !isSearchActive {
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
                            sendMessage: { await sendMessage() },
                            showOptionsFileButton: true
                        )
                    }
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
    
    @ViewBuilder
    private func userMessageView(for message: ChatMessage) -> some View {
        Spacer()
        VStack(alignment: .trailing) {
            HighlightedText(
                message: message.content ?? "",
                searchText: searchText,
                isUser: true,
                isLastMessage: false,
                files: message.files,
                applyBackground: true,
                isAnimating: .constant(false),
                showOptions: $showOptions
            )
            .cornerRadius(16)
            .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
            .contextMenu {
                MessageContextMenuView(
                    message: message,
                    onCopy: {
                        self.toastMessage = "Text copied."
                        self.toastType = .copy
                        self.isShowingToast = true
                    },
                    onBookmarkToggle: { updatedMessage in
                        chatViewModel.updateBookmark(for: updatedMessage)
                        self.toastMessage = (updatedMessage.isBookmarked ?? false) ? "Message unsaved." : "Message saved."
                        self.toastType = .saved
                        self.isShowingToast = true
                    },
                    onLikeToggle: { updatedMessage in
                        chatViewModel.updateLike(for: updatedMessage)
                        self.toastMessage = "Thank you for your feedback!"
                        self.toastType = .feedback
                        self.isShowingToast = true
                    },
                    onDislikeToggle: { updatedMessage in
                        chatViewModel.updateDislike(for: updatedMessage)
                        self.toastMessage = "Thank you for your feedback!"
                        self.toastType = .feedbackNegative
                        self.isShowingToast = true
                    },
                    showLikeDislikeButtons: true
                )
            }
            MessageStatusBarView(message: message, showSavedText: true)
        }
    }
    
    @ViewBuilder
    private func assistantMessageView(for message: ChatMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                HighlightedText(
                    message: message.content ?? "",
                    searchText: searchText,
                    isUser: false,
                    isLastMessage: chatViewModel.messages.last?.id == message.id,
                    files: [],
                    onAnimationComplete: {
                        chatViewModel.onAnimationComplete?()
                    },
                    applyBackground: false,
                    isAnimating: $isAnimating,
                    showOptions: .constant(false)
                )
                .cornerRadius(16)
                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                .contextMenu {
                    MessageContextMenuView(
                        message: message,
                        onCopy: {
                            self.toastMessage = "Text copied."
                            self.toastType = .copy
                            self.isShowingToast = true
                        },
                        onBookmarkToggle: { updatedMessage in
                            chatViewModel.updateBookmark(for: updatedMessage)
                            self.toastMessage = (updatedMessage.isBookmarked ?? false) ? "Message unsaved." : "Message saved."
                            self.toastType = .saved
                            self.isShowingToast = true
                        },
                        onLikeToggle: { updatedMessage in
                            chatViewModel.updateLike(for: updatedMessage)
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedback
                            self.isShowingToast = true
                        },
                        onDislikeToggle: { updatedMessage in
                            chatViewModel.updateDislike(for: updatedMessage)
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedbackNegative
                            self.isShowingToast = true
                        },
                        showLikeDislikeButtons: true
                    )
                }
                MessageStatusBarView(message: message, showSavedText: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.trailing, 40)
        .padding(.top, 8)
    }
    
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
    
    private func sendMessage() async {
        guard let chatId = chatViewModel.chat?.id, let userId = userViewModel.user?.id else {
            print("No chat selected or user ID is missing")
            return
        }
        
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        messageText = ""
        
        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let messageToSend: String? = currentMessageText.isEmpty ? nil : currentMessageText
        
        if messageToSend == nil && uploadedFileUrls.isEmpty {
            print("No message or files to send")
            return
        }
        
        let filesToSend: [customFilesType]? = uploadedFileUrls.isEmpty ? nil : uploadedFileUrls.map { customFilesType(link: $0) }
        
        let currentDate = Date()
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            content: messageToSend,
            isUser: true,
            files: filesToSend,
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        chatViewModel.messages.append(newMessage)
        
        Task {
            await chatViewModel.sendMessage(
                chatId: chatId,
                message: currentMessageText,
                userId: userId,
                files: uploadedFileUrls.isEmpty ? nil : uploadedFileUrls
            )
        }
        
        //        await withTaskGroup(of: Void.self) { group in
        //            group.addTask(priority: .background) {
        //                print("Background task started")
        //                await chatViewModel.sendMessage(
        //                    chatId: chatId,
        //                    message: currentMessageText,
        //                    userId: userId,
        //                    files: uploadedFileUrls
        //                )
        //                print("Background task completed")
        //            }
        //        }
        
        fileUploadViewModel.uploadedFileUrl.removeAll()
    }
    
    private func scrollToIndicator(_ scrollViewProxy: ScrollViewProxy) {
        if chatViewModel.isLoadingMessages {
            withAnimation {
                scrollViewProxy.scrollTo("loadingIndicator", anchor: .center)
            }
        } else if let lastMessage = chatViewModel.messages.last {
            withAnimation {
                scrollViewProxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
}
