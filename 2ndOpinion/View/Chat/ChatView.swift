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
    @Environment(\.modelContext) private var viewContext
    
    @StateObject var healthKitManager = HealthKitManager.shared
    
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var forceUpdate = false
    @State private var isOpenAILoading = false
    @State private var isLLAMALoading = false
    
    @State private var messageText: String = ""
    @State private var messages: [ChatMessageModelData] = []
    
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var isLoading = false
    
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var focuseField = false
    @State private var selectedResultIndex: Int?
    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    
    var body: some View {
        AnimatedSideBar(
            rotatesWhenExpands: false,
            disableInteraction: true,
            sideMenuWidth: 320,
            cornerRadius: 0,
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
                                              title: "Doctor AI")
                            Spacer()
                        }
                        ChatInterface(isSearchActive: isSearchActive)
                            .onAppear() {
                                //TODO: fix this logic here it leads to empty chatview (user is not present while we are trying to retrieve chat messages)
                                Task {
                                    //TODO: cleanup debug purpose only
                                    
                                    //                                    await chatViewModel.fetchAllChats()
                                    //                                    await userViewModel.profile()
                                    //                                    await userViewModel.profileCustomQuery()
                                    if let user = userViewModel.user {
                                        await chatViewModel.getChatByUserID(user.id)
                                    } else {
                                        print("User data is not available")
                                    }
                                    
                                    await chatViewModel.fetchMessagesForChat(chatId: chatViewModel.chat?.id ?? "")
                                    await userViewModel.profile()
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
        } background: {
            Rectangle()
                .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
        }
        .fullScreenCover(isPresented: $openUserProfile) {
            if let user = userViewModel.user {
                UserProfile(user: user)
            }
        }
        .fullScreenCover(isPresented: $openSavedMessages) {
            SavedMessagesView()
        }
    }
    
    var searchResults: [ChatMessage] {
        if searchText.isEmpty {
            return chatViewModel.messages
        } else {
            return chatViewModel.messages.filter { message in
                if let content = message.content, !content.isEmpty {
                    return content.localizedCaseInsensitiveContains(searchText)
                } else {
                    return ((message.content?.localizedCaseInsensitiveContains(searchText)) != nil)
                }
            }
        }
    }
    
    @ViewBuilder
    func ChatInterface(isSearchActive: Bool) -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        VStack {
                            ForEach($chatViewModel.messages, id: \.id) { $message in
                                HStack {
                                    if let isUser = message.isUser, isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(message: message.content ?? "", searchText: searchText)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color(hex: "EBF5FF"))
                                                .cornerRadius(16)
                                                .contextMenu {
                                                    MessageContextMenuView(message: $message)
                                                }
                                            MessageStatusBarView(message: $message)
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading) {
                                                if chatViewModel.messages.last?.id == message.id && isLoading {
                                                    ProgressView()
                                                        .padding(.bottom, 8)
                                                }
                                                HighlightedText(message: message.content ?? "", searchText: searchText)
                                                    .padding(.vertical, 2)
                                                    .padding(.horizontal, 12)
                                                    .background(Color(.systemGray6))
                                                    .cornerRadius(16)
                                                    .contextMenu {
                                                        MessageContextMenuView(message: $message)
                                                    }
                                                MessageStatusBarView(message: $message)
                                            }
                                            .frame(minWidth: 50, minHeight: 50)
                                        }
                                        .padding(.top, 8)
                                    }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .defaultScrollAnchor(.bottom)
                    .onTapGesture {
                        self.hideKeyboard()
                    }
                    .onChange(of: messages.count) {
                        scrollToBottom(scrollViewProxy)
                    }
                    .onChange(of: isLoading) {
                        if !isLoading {
                            scrollToBottom(scrollViewProxy)
                        }
                    }
                    .onChange(of: forceUpdate) {
                        scrollToBottom(scrollViewProxy)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        if let index = index {
                            let reversedIndex = searchResults.count - 1 - index
                            let result = searchResults[reversedIndex]
                            withAnimation {
                                scrollViewProxy.scrollTo(result.id, anchor: .center)
                            }
                        }
                    }
                }
                VStack(spacing: 0) {
                    SearchResultsFooter(
                        searchText: searchText,
                        searchResults: searchResults,
                        selectedResultIndex: selectedResultIndex
                    )
                    
                    if searchText.isEmpty || searchResults.isEmpty {
                        HStack {
                            TextField("Message", text: $messageText, axis: .vertical)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(.horizontal)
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
                                    sendMessage()
                                } label: {
                                    Image("send")
                                }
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
                        if let currentIndex = selectedResultIndex, currentIndex < searchResults.count - 1 {
                            selectedResultIndex = currentIndex + 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    },
                    onNext: {
                        if let currentIndex = selectedResultIndex, currentIndex > 0 {
                            selectedResultIndex = currentIndex - 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    }
                )
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty, let chatId = chatViewModel.chat?.id else {
            print("No message text or chat selected")
            return
        }
        
        Task {
            await chatViewModel.sendMessage(chatId: chatId, message: messageText)
            messageText = ""
        }
    }
    
    private func scrollToBottom(_ scrollViewProxy: ScrollViewProxy) {
        guard !messages.isEmpty else { return }
        withAnimation {
            scrollViewProxy.scrollTo(
                messages[messages.count - 1].id,
                anchor: .bottom
            )
        }
    }
}

#Preview {
    ChatView()
}
