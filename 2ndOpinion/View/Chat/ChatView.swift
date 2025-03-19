//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import PhotosUI
import Amplify
import UniformTypeIdentifiers
import FileProvider

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var openMedicalRecordsView = false
    @State private var openSourcesView = false
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var showScrollButton = false
    @State private var isAnimating: Bool = false
    @State private var isUserScrollingUp: Bool = false
    @State private var focuseField = false
    @State private var showOptions = false
    @State private var isDocumentPickerPresented = false
    @State private var showPhotoPicker = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var scrollOffsetBottom: CGFloat = 0
    @State private var initialOffset: CGFloat = 0
    @State private var dragOffset: CGFloat = 0
    @State private var selectedResultIndex: Int?
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    @State private var showVoiceChatHeader = false

    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    
    var body: some View {
        ZStack {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                sideMenuWidth: 320,
                cornerRadius: 0,
                onSwipeLeft: {
                    focuseField1 = false
                },
                showMenu: $showMenu
            ) { safeArea in
                NavigationStack {
                    ZStack {
                        VStack {
                            if showVoiceChatHeader {
                                VoiceChatHeaderView(showVoiceChatHeader: $showVoiceChatHeader)
                            }
                            if isSearchActive {
                                SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                    .focused($searchFieldIsFocused)
                                Spacer()
                            } else {
                                NavigationBarView(isSearching: $isSearchActive,
                                                  searchText: $searchText,
                                                  showMenu: $showMenu,
                                                  focuseField: $focuseField,
                                                  focuseFieldKeabord: _focuseField1,
                                                  title: "2ND Opinion",
                                                  showVoiceChatHeader: $showVoiceChatHeader
                                )
                                
                                Spacer()
                            }
                            ChatInterface(isSearchActive: isSearchActive)
                                .onAppear {
                                    Task {
                                        await userViewModel.fetchAssociatedAccounts()
                                        if let user = userViewModel.user {
                                            await chatViewModel.getChatByUserID(user.id)
                                            if let chat = chatViewModel.chat {
                                                print("Chat loaded successfully: \(chat.id)")
                                                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                                                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
                                            } else {
                                                print("Failed to load chat for user: \(user.id)")
                                            }
                                        } else {
                                            print("User data is not available")
                                        }
                                    }
                                }
                                .onChange(of: searchText) { newValue in
                                    if let chatId = chatViewModel.chat?.id {
                                        Task {
                                            await chatViewModel.searchChatMessages(chatId: chatId, query: newValue.isEmpty ? nil : newValue)
                                        }
                                    } else {
                                        print("Chat ID is not available yet.")
                                    }
                                }
                        }
                        .onChange(of: isSearchActive) { newValue in
                            if newValue {
                                searchFieldIsFocused = true
                            } else {
                                searchFieldIsFocused = false
                            }
                        }
                    }
                }
            }
            menuView: { safeArea in
                if let user = self.userViewModel.user {
                    SideBarProfile(user: user, closeMenu: { navigationTo in
                        showMenu = false
                        switch navigationTo {
                        case .profile:
                            openUserProfile = true
                        case .savedMessages:
                            openSavedMessages = true
                        case .medicalRecords:
                            openMedicalRecordsView = true
                        case .sources:
                            openSourcesView = true
                        }
                    })
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
            }
            
            DraggableOverlay(isOpen: $openUserProfile) {
                if let user = userViewModel.user {
                    UserProfile(openUserProfile: $openUserProfile, user: user)
                }
            }
            
            DraggableOverlay(isOpen: $openMedicalRecordsView) {
                MedicalRecordsView(openMedecalRecordsView: $openMedicalRecordsView)
            }
            
            DraggableOverlay(isOpen: $openSavedMessages) {
                SavedMessagesView(openSavedMessages: $openSavedMessages)
            }
            
            DraggableOverlay(isOpen: $openSourcesView) {
                SourcesView(openSourcesView: $openSourcesView)
            }
        }
        .animation(.easeInOut, value: openUserProfile || openMedicalRecordsView || openSavedMessages || openSourcesView)
    }
    
    @ViewBuilder
    func ChatInterface(isSearchActive: Bool) -> some View {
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
                                        let contentHeight = geometry.size.height
                                        let screenHeight = UIScreen.main.bounds.height
                                        
                                        if maxY <= screenHeight {
                                            showScrollButton = false
                                        } else {
                                            showScrollButton = true
                                        }
                                    }
                            }
                        )
                        if chatViewModel.isLoadingMessages || chatViewModel.isLoadingFirstMessages  {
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
                    .onChange(of: isUserScrollingUp) { isScrollingUp in
                        if isScrollingUp {
                            showScrollButton = true
                        } else if scrollOffsetBottom >= initialOffset {
                            showScrollButton = false
                        }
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
                    .onChange(of: chatViewModel.isLoadingMessages) {
                        scrollToIndicator(scrollViewProxy)
                    }
                    .onChange(of: scrollOffset) { newValue in
                        handleScroll(newOffset: newValue)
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
                            isDocumentPickerPresented: $isDocumentPickerPresented,
                            showPhotoPicker: $showPhotoPicker,
                            selectedFiles: $selectedDocumentURLs,
                            selectedImages: $selectedImages,
                            isFocused: $focuseField1,
                            isSearchActive: isSearchActive,
                            isAnimating: isAnimating,
                            sendMessage: { await sendMessage() }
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
        print("Uploaded file URLs: \(uploadedFileUrls)")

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
        
        print("Sending message: \(newMessage)")
        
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
        print("Message sending finished")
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
    
    // Extracted message view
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
    
    // User message view
    @ViewBuilder
    private func userMessageView(for message: ChatMessage) -> some View {
        Spacer()
        VStack(alignment: .trailing) {
            let processedFiles = (message.files ?? []).compactMap { $0 }  
            let fileUrls = processedFiles.map {
                if let thumbnail = $0.thumbnail, !thumbnail.isEmpty {
                    return thumbnail
                } else if let avatar = $0.link, !avatar.isEmpty {
                    return avatar
                } else {
                    return $0.link ?? ""
                }
            }
            HighlightedText(
                message: message.content ?? "",
                searchText: searchText,
                isUser: true,
                isLastMessage: false,
                files: fileUrls,
                applyBackground: true,
                isAnimating: .constant(false),
                showOptions: $showOptions
            )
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
                        if updatedMessage.likeStatus == 1 {
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedback
                        } else {
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedback
                        }
                        self.isShowingToast = true
                    },
                    onDislikeToggle: { updatedMessage in
                        chatViewModel.updateDislike(for: updatedMessage)
                        if updatedMessage.likeStatus == -1 {
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedbackNegative
                        } else {
                            self.toastMessage = "Thank you for your feedback!"
                            self.toastType = .feedbackNegative
                        }
                        self.isShowingToast = true
                    },
                    showLikeDislikeButtons: true
                )
            }
            MessageStatusBarView(message: message, showSavedText: true)
        }

    }

    // Assistant message view
    @ViewBuilder
    private func assistantMessageView(for message: ChatMessage, scrollProxy: ScrollViewProxy) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                HighlightedText(
                    message: message.content ?? "",
                    searchText: searchText,
                    isUser: false,
                    isLastMessage: chatViewModel.messages.last?.id == message.id, files: [],
                    onAnimationComplete: {
                        chatViewModel.onAnimationComplete?()
                    },
                    applyBackground: false, isAnimating: $isAnimating,
                    showOptions: .constant(false)
                )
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
                            if updatedMessage.likeStatus == 1 {
                                self.toastMessage = "Thank you for your feedback!"
                                self.toastType = .feedback
                            } else {
                                self.toastMessage = "Thank you for your feedback!"
                                self.toastType = .feedback
                            }
                            self.isShowingToast = true
                        },
                        onDislikeToggle: { updatedMessage in
                            chatViewModel.updateDislike(for: updatedMessage)
                            if updatedMessage.likeStatus == -1 {
                                self.toastMessage = "Thank you for your feedback!"
                                self.toastType = .feedbackNegative
                            } else {
                                self.toastMessage = "Thank you for your feedback!"
                                self.toastType = .feedbackNegative
                            }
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
}

#Preview {
    ChatView()
}
