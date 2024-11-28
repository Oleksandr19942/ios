//
//  SavedMessagesView.swift
//  2ndOpinion
//
//  Created by Nikandr on 19.07.2024.
//

import SwiftUI
import SwiftData
import Amplify
import UniformTypeIdentifiers

struct SavedMessagesView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @Environment(\.modelContext) private var viewContext
    @Environment(\.dismiss) var dismiss
    @Query private var users: [UserModelData]
    @State private var messages: [ChatMessageModelData] = []
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    
    @State private var close: Bool = false
    @State private var isSearching = false
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var selectedResultIndex: Int?
    @State private var isLoading: Bool = false
    @State private var forceUpdate = false
    @FocusState private var searchFieldIsFocused: Bool
    
    var body: some View {
        NavigationStack {
            ChatInterface(isSearchActive: isSearchActive)
                .onAppear {
        
                }
                .foregroundColor(.black)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbar {
                    if isSearchActive {
                        ToolbarItem(placement: .principal) {
                            SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                .padding(.horizontal, -16)
                                .focused($searchFieldIsFocused)
                        }
                    } else {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { dismiss() }) {
                                HStack {
                                    Image(.arrowLeft)
                                        .foregroundColor(Color(hex: "#2B99D2"))
                                    Text("Back")
                                        .foregroundColor(Color(hex: "#2B99D2"))
                                }
                            }
                        }
                        
                        ToolbarItem(placement: .principal) {
                            Text("Saved Messages")
                                .font(.headline)
                        }
                        
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: {
                                withAnimation {
                                    isSearchActive = true
                                }
                                searchFieldIsFocused = true
                            }) {
                                Image(.search)
                            }
                        }
                    }
                }
        }
    }
    
    var searchResults: [ChatMessage] {
        if searchText.count < 3 {
            return []
        } else {
            return chatViewModel.bookmarkedMessagesSaved.filter { message in
                if let content = message.content, !content.isEmpty {
                    return content.localizedCaseInsensitiveContains(searchText)
                } else {
                    return false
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
                            ForEach(chatViewModel.bookmarkedMessagesSaved, id: \.id) { message in
                                HStack {
                                    if let isUser = message.isUser, isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(message: message.content ?? "", searchText: searchText)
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
                                                        }
                                                    )
                                                }
                                            MessageStatusBarView(message: message, showSavedText: false)
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading) {
                                                HighlightedText(message: message.content ?? "", searchText: searchText)
                                                    .padding(.vertical, 8)
                                                    .padding(.horizontal, 12)
                                                    .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                                    .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                    .cornerRadius(16)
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
                                                            }
                                                        )
                                                    }


                                                MessageStatusBarView(message: message, showSavedText: false)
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
                    }
                    .defaultScrollAnchor(.bottom)
                    .onTapGesture {
                        self.hideKeyboard()
                    }
                    .onChange(of: messages.count) {
                        scrollToBottom(scrollViewProxy)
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
                        guard let index = index, !searchResults.isEmpty else { return }
                        let reversedIndex = searchResults.count - 1 - index
                        if reversedIndex >= 0 && reversedIndex < searchResults.count {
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
                                .focused($searchFieldIsFocused, equals: true)
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now()) {
                                        self.searchFieldIsFocused = true
                                    }
                                }
                                .disabled(isSearchActive)
                            
                            if !messageText.isEmpty {
                                Button {
                                    saveMessage()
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
    
    private func saveMessage() {
        guard !messageText.isEmpty, let chatId = chatViewModel.chat?.id else {
            print("No message text or chat selected")
            return
        }
        
        let currentMessageText = messageText
        let currentDate = Date()

        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            content: currentMessageText,
            isUser: true,
            likeStatus: nil, 
            isBookmarked: true,
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        Task {
            await chatViewModel.addSavedMessage(message: newMessage)
        }
        messageText = ""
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
    
    private func saveMyMessage(_ messageText: String) {
    }
}

#Preview {
    SavedMessagesView()
}
