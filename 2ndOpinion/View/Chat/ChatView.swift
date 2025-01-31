//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import SwiftData
import Amplify
import UniformTypeIdentifiers

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var messageText: String = ""
    @State private var searchResults: [ChatMessage] = []
    
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var focuseField = false
    @State private var selectedResultIndex: Int?
    @State private var isAnimating: Bool = false
    @State private var scrollOffsetBottom: CGFloat = 0
    @State private var isUserScrollingUp: Bool = false
    @State private var initialOffset: CGFloat = 0
    @State private var showScrollButton = false
    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    @State private var dragOffset: CGFloat = 0
    @State private var dragOffsetA: CGFloat = 0
    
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
                                                  title: "2ND Opinion")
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
                        }
                    })
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
            }
            
            if openUserProfile {
                if let user = userViewModel.user {
                    UserProfile(openUserProfile: $openUserProfile, user: user)
                        .zIndex(1)
                        .offset(x: dragOffsetA)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.translation.width > 0 {
                                        dragOffsetA = value.translation.width
                                    }
                                }
                                .onEnded { value in
                                    if value.translation.width > 100 {
                                        openUserProfile = false
                                    }
                                    withAnimation {
                                        dragOffsetA = 0
                                    }
                                }
                        )
                        .transition(.move(edge: .trailing))
                }
            }
            
            if openSavedMessages {
                SavedMessagesView(openSavedMessages: $openSavedMessages)
                    .zIndex(1)
                    .offset(x: dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if value.translation.width > 0 {
                                    dragOffset = value.translation.width
                                }
                            }
                            .onEnded { value in
                                if value.translation.width > 100 {
                                    openSavedMessages = false
                                }
                                withAnimation {
                                    dragOffset = 0
                                }
                            }
                    )
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut, value: openUserProfile)
        .animation(.easeInOut, value: openSavedMessages)
    }
    
    @ViewBuilder
    func ChatInterface(isSearchActive: Bool) -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        if chatViewModel.isLoadingPagination {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                                .padding()
                        }
                        ScrollOffsetView(offset: $scrollOffset)
                            .frame(height: 0)
                        VStack {
                            ForEach(chatViewModel.messages, id: \.id) { message in
                                HStack {
                                    if let isUser = message.isUser, isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(
                                                message: message.content ?? "",
                                                searchText: searchText,
                                                isUser: true,
                                                isLastMessage: false,
                                                isAnimating: .constant(false)
                                            )
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color(hex: "EBF5FF"))
                                            .cornerRadius(16)
                                            .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                            .contextMenu {
                                                MessageContextMenuView(
                                                    message: message,
                                                    onBookmarkToggle: { updatedMessage in
                                                        chatViewModel.updateBookmark(for: updatedMessage)
                                                    },
                                                    onLikeToggle: { updatedMessage in
                                                        chatViewModel.updateLike(for: updatedMessage)
                                                    },
                                                    onDislikeToggle: { updatedMessage in
                                                        chatViewModel.updateDislike(for: updatedMessage)
                                                    },
                                                    showLikeDislikeButtons: true
                                                )
                                            }
                                            MessageStatusBarView(message: message, showSavedText: true)
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading) {
                                                HighlightedText(
                                                    message: message.content ?? "",
                                                    searchText: searchText,
                                                    isUser: false,
                                                    isLastMessage: chatViewModel.messages.last?.id == message.id,
                                                    onAnimationComplete: {
                                                        chatViewModel.onAnimationComplete?()
                                                    },
                                                    isAnimating: $isAnimating
                                                )
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 12)
                                                .cornerRadius(16)
                                                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                .contextMenu {
                                                    MessageContextMenuView(
                                                        message: message,
                                                        onBookmarkToggle: { updatedMessage in
                                                            chatViewModel.updateBookmark(for: updatedMessage)
                                                            
                                                        },
                                                        onLikeToggle: { updatedMessage in
                                                            chatViewModel.updateLike(for: updatedMessage)
                                                        },
                                                        onDislikeToggle: { updatedMessage in
                                                            chatViewModel.updateDislike(for: updatedMessage)
                                                        },
                                                        showLikeDislikeButtons: true
                                                    )
                                                }
                                                
                                                MessageStatusBarView(message: message, showSavedText: true)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.top, 8)
                                    }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(.horizontal, 16)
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
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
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
                    }
                    .onChange(of: isUserScrollingUp) { isScrollingUp in
                        if isScrollingUp {
                            showScrollButton = true
                        } else if scrollOffsetBottom >= initialOffset {
                            showScrollButton = false
                        }
                    }
                    .onChange(of: chatViewModel.isLoadingMessages) {
                        scrollToIndicator(scrollViewProxy)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        guard let index = index, !searchResults.isEmpty else { return }
                        let reversedIndex = searchResults.count - 1 - index
                        if reversedIndex >= 0 && reversedIndex < searchResults.count {
                            let result = searchResults[reversedIndex]
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation {
                                    scrollViewProxy.scrollTo(result.id, anchor: .top)
                                }
                            }
                        }
                    }
                    .onChange(of: searchText) { newText in
                        if newText.count >= 3 {
                            searchResults = chatViewModel.messages.filter { message in
                                if let content = message.content, !content.isEmpty {
                                    return content.localizedCaseInsensitiveContains(newText)
                                } else {
                                    return false
                                }
                            }
                            selectedResultIndex = searchResults.isEmpty ? nil : 0
                        } else {
                            searchResults = []
                            selectedResultIndex = nil
                        }
                    }
                    .onChange(of: scrollOffset) { newValue in
                        handleScroll(newOffset: newValue)
                    }
                    .overlay(
                        Group {
                            if !isSearchActive {
                                Button(action: {
                                    withAnimation {
                                        scrollViewProxy.scrollTo(chatViewModel.messages.last?.id, anchor: .bottom)
                                    }
                                    showScrollButton = false
                                }) {
                                    Image(.scrollBotton)
                                        .frame(width: 44, height: 44)
                                }
                                .padding(.bottom, 40)
                                .padding(.trailing, 20)
                                .opacity(showScrollButton ? 1 : 0)
                            }
                        },
                        alignment: .bottomTrailing
                    )
                }
                VStack(spacing: 0) {
                    SearchResultsFooter(
                        searchText: searchText,
                        searchResults: searchResults,
                        selectedResultIndex: selectedResultIndex
                    )
                    .contentShape(Rectangle())
                    
                    if !isSearchActive {
                        HStack {
                            TextField("Message", text: $messageText, axis: .vertical)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(.horizontal)
                                .padding(.vertical, messageText.count > 30 ? 8 : 0)
                                .frame(minHeight: 40)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(.grey242), lineWidth: 1)
                                )
                                .lineLimit(1...10)
                                .focused($focuseField1, equals: true)
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now()) {
                                        self.focuseField = true
                                    }
                                }
                                .disabled(isSearchActive)
                            
                            if !messageText.isEmpty {
                                Button {
                                    Task {
                                        await sendMessage()
                                    }
                                } label: {
                                    Image("send")
                                }
                                .disabled(isAnimating)
                                .transition(.opacity)
                                .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty)
                            }
                        }
                        .padding(.bottom, 16)
                        .padding(.horizontal, 20)
                    }
                }
            }
            
            if !searchText.isEmpty && !searchResults.isEmpty {
                SearchNavigationView(
                    selectedResultIndex: $selectedResultIndex,
                    searchResultsCount: searchResults.count,
                    onPrevious: {
                        if let currentIndex = selectedResultIndex {
                            if currentIndex < searchResults.count - 1 {
                                selectedResultIndex = currentIndex + 1
                            }
                        } else {
                            selectedResultIndex = 0
                        }
                    },
                    onNext: {
                        if let currentIndex = selectedResultIndex {
                            if currentIndex > 0 {
                                selectedResultIndex = currentIndex - 1
                            }
                        } else {
                            selectedResultIndex = searchResults.count - 1
                        }
                    }
                )
                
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
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let chatId = chatViewModel.chat?.id, let userId = userViewModel.user?.id else {
            print("No message text or chat selected")
            return
        }
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        messageText = ""
        
        let currentDate = Date()
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            content: currentMessageText,
            isUser: true,
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        chatViewModel.messages.append(newMessage)
        await withTaskGroup(of: Void.self) { group in
            group.addTask(priority: .background) {
                print("Background task started")
                await chatViewModel.sendMessage(chatId: chatId, message: currentMessageText, userId: userId)
                print("Background task completed")
            }
        }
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
}

#Preview {
    ChatView()
}
