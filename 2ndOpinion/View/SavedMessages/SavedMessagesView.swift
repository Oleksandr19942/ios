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
    @EnvironmentObject var userViewModel: UserViewModel
    @Environment(\.modelContext) private var viewContext
    @Environment(\.dismiss) var dismiss
    @Query private var users: [UserModelData]
    @State private var messages: [ChatMessageModelData] = []
    @State private var searchResults: [ChatMessage] = []
    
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
            VStack(spacing: 0) {
                VStack {
                    HStack {
                        if !isSearchActive {
                            Button(action: { dismiss() }) {
                                HStack {
                                    Image(systemName: "chevron.left")
                                        .foregroundColor(Color(hex: "#2B99D2"))
                                    Text("Back")
                                        .foregroundColor(Color(hex: "#2B99D2"))
                                }
                            }
                            .padding(.leading)
                        }
                        Spacer()
                        if isSearchActive {
                            SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                .focused($searchFieldIsFocused)
                        }
                        Spacer()
                        if !isSearchActive {
                            Button(action: {
                                isSearchActive = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    searchFieldIsFocused = true
                                }
                            }) {
                                Image(.search)
                            }
                            .padding(.trailing)
                        }
                    }
                    .padding(.top, 8)
                    .overlay(
                        Group {
                            if !isSearchActive {
                                Text("Saved Messages")
                                    .font(.headline)
                                    .foregroundColor(.black)
                                    .allowsHitTesting(false)
                            }
                        },
                        alignment: .center
                    )
                }
                
                ChatInterface(isSearchActive: isSearchActive)
                    .onAppear {
                        if chatViewModel.savedMessagesChat == nil {
                            Task {
                                await chatViewModel.getSavedMessagesChatOrCreate(userID: userViewModel.user?.id ?? "")
                            }
                        }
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
                            ForEach(chatViewModel.bookmarkedMessages, id: \.id) { message in
                                HStack {
                                    if let isUser = message.isUser, isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(message: message.content ?? "", searchText: searchText, isUser: true,
                                                            isLastMessage: false,
                                                            isAnimating: .constant(false))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color(hex: "EBF5FF"))
                                            .cornerRadius(16)
                                            .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                            .contextMenu {
                                                SavedMessagesContextMenu(
                                                    message: message,
                                                    onBookmarkToggle: { updatedMessage in
                                                        chatViewModel.updateBookmarkSave(for: updatedMessage)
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
                                                HighlightedText(message: message.content ?? "", searchText: searchText, isUser: true,
                                                                isLastMessage: false,
                                                                isAnimating: .constant(false))
                                                .padding(.vertical, 8)
                                                .padding(.horizontal, 12)
                                                .background(RoundedRectangle(cornerRadius: 16).foregroundColor(.clear))
                                                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                .cornerRadius(16)
                                                .contextMenu {
                                                    SavedMessagesContextMenu(
                                                        message: message,
                                                        onBookmarkToggle: { updatedMessage in
                                                            chatViewModel.updateBookmarkSave(for: updatedMessage)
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
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation {
                                    scrollViewProxy.scrollTo(result.id, anchor: .top)
                                }
                            }
                        }
                    }
                    .onChange(of: searchText) { newText in
                        if newText.count >= 3 {
                            searchResults = chatViewModel.bookmarkedMessagesSaved.filter { message in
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
                    //                    .overlay(
                    //                        Button(action: {
                    //                            withAnimation {
                    //                                scrollViewProxy.scrollTo(chatViewModel.bookmarkedMessagesSaved.last?.id, anchor: .bottom)
                    //                            }
                    //                        }) {
                    //                            Image(.scrollBotton)
                    //                                .frame(width: 44, height: 44)
                    //                                .background(Color.white.opacity(0.8))
                    //                                .clipShape(Circle())
                    //                                .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 0)
                    //                        }
                    //                        .padding(.bottom, 40)
                    //                        .padding(.trailing, 20),
                    //                        alignment: .bottomTrailing
                    //                    )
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
            .onAppear {
                Task {
                    if chatViewModel.savedMessagesChat == nil {
                        await chatViewModel.getSavedMessagesChatOrCreate(userID: userViewModel.user?.id ?? "")
                    }
                    await chatViewModel.fetchSavedMessages(chatId: chatViewModel.savedMessagesChat!.id)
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
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, let chatId = chatViewModel.savedMessagesChat?.id else {
            print("No message text or chat selected")
            return
        }
        
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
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
