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
    @Environment(\.dismiss) var dismiss
    @Binding var openSavedMessages: Bool
    @State private var searchResults: [ChatMessage] = []
    
    @State private var messageText: String = ""
    @State private var isSearching = false
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var selectedResultIndex: Int?
    @FocusState private var searchFieldIsFocused: Bool
    @State private var showScrollButton = false
    @State private var scrollOffset: CGFloat = 0
    @State private var isUserScrollingUp: Bool = false
    @State private var initialOffset: CGFloat = 0
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack {
                    HStack {
                        if !isSearchActive {
                            BackButtonView(dismiss: { openSavedMessages = false })
                        }
                        Spacer()
                        if isSearchActive {
                            SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                .focused($searchFieldIsFocused)
                        }
                        Spacer()
                        if !isSearchActive {
                            SearchButton(isSearchActive: $isSearchActive, searchFieldIsFocused: $searchFieldIsFocused)
                        }
                    }
                    .padding(.top, 8)
                    .overlay(
                        SavedMessagesHeader(isSearchActive: isSearchActive),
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
                if chatViewModel.isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                    Spacer()
                } else if chatViewModel.bookmarkedMessages.isEmpty {
                    EmptyStateView()
                        .gesture(
                            DragGesture()
                                .onEnded { value in
                                    if value.translation.width > 100 {
                                        openSavedMessages = false
                                    }
                                }
                        )
                } else {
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
                            if chatViewModel.addSavedMessageIsLoading {
                                HStack {
                                    Spacer()
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#2B99D2")))
                                        .padding()
                                }
                                .padding(.trailing, 8)
                            }
                        }
                        .defaultScrollAnchor(.bottom)
                        .onTapGesture {
                            self.hideKeyboard()
                        }
                        .onChange(of: isUserScrollingUp) { isScrollingUp in
                            if isScrollingUp {
                                showScrollButton = true
                            } else if scrollOffset >= initialOffset {
                                showScrollButton = false
                            }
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
                        .overlay(
                            Group {
                                if !isSearchActive {
                                    Button(action: {
                                        withAnimation {
                                            scrollViewProxy.scrollTo(chatViewModel.bookmarkedMessages.last?.id, anchor: .bottom)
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
                    await chatViewModel.fetchSavedMessages()
                }
            }
            .gesture(
                DragGesture()
                    .onEnded { value in
                        if value.translation.width > 100 {
                            openSavedMessages = false
                        }
                    }
            )
            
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
}

#Preview {
    SavedMessagesView(openSavedMessages: .constant(true))
}
