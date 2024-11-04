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
    @Environment(\.modelContext) private var viewContext
    @Environment(\.dismiss) var dismiss
    @Query private var users: [UserModelData]
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [ChatMessageModelData] = []
    
    @State private var close: Bool = false
    @State private var isSearching = false
    @State private var searchText = ""
    @State private var selectedResultIndex: Int?
    
    var body: some View {
        NavigationStack {
            ChatInterface()
                .onAppear {
                    getSavedMessages()
                }
                .foregroundColor(.black)
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbar {
                    if isSearching {
                        ToolbarItem(placement: .principal) {
                            SearchBarView(searchText: $searchText, isSearching: $isSearching)
                                .padding(.horizontal, -16)
                        }
                    } else {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button(action: { dismiss() }) {
                                HStack {
                                    Image(.arrowLeft)
                                    Text("Back")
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
                                    isSearching = true
                                }
                            }) {
                                Image(.search)
                            }
                        }
                    }
                }
        }
    }
    
    var searchResults: [ChatMessageModelData] {
        if searchText.isEmpty {
            return messages
        } else {
            return messages.filter { message in
                if let content = message.content, !content.isEmpty {
                    return content.localizedCaseInsensitiveContains(searchText)
                } else {
                    return message.text.localizedCaseInsensitiveContains(searchText)
                }
            }
        }
    }
    
    @ViewBuilder
    func ChatInterface() -> some View {
        ZStack(alignment: .bottomTrailing) {
            VStack {
                ScrollViewReader { scrollViewProxy in
                    ScrollView {
                        VStack {
                            ForEach(messages, id: \.self) { message in
                                HStack {
                                    if message.isUser {
                                        Spacer()
                                        VStack(alignment: .trailing) {
                                            HighlightedText(message: message.text, searchText: searchText)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color(hex: "EBF5FF"))
                                                .cornerRadius(16)
                                                .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                                .contextMenu {
                                                    SavedMessagesContextMenu(
                                                        onCopy: {
                                                            UIPasteboard.general.setValue(
                                                                message.text,
                                                                forPasteboardType: UTType.plainText.identifier
                                                            )
                                                        },
                                                        onRemove: {
                                                            removeSavedMessage(message)
                                                        }
                                                    )
                                                }
                                        }
                                        .padding(.leading, 60)
                                        .padding(.top, 8)
                                    } else {
                                        HighlightedText(message: message.text, searchText: searchText)
                                            .padding()
                                            .padding(.vertical, 2)
                                            .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 16))
                                            .contextMenu {
                                                SavedMessagesContextMenu(
                                                    onCopy: {
                                                        UIPasteboard.general.setValue(
                                                            message.text,
                                                            forPasteboardType: UTType.plainText.identifier
                                                        )
                                                    },
                                                    onRemove: {
                                                        removeSavedMessage(message)
                                                    }
                                                )
                                            }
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
                    .onChange(of: searchText) { newValue in
                        isSearching = !newValue.isEmpty
                        scrollToFirstMatch(scrollViewProxy)
                        if newValue.isEmpty {
                            selectedResultIndex = nil
                        } else {
                            selectedResultIndex = 0
                        }
                    }
                    .onChange(of: messages.count) {
                        scrollToBottom(scrollViewProxy)
                    }
                    .onChange(of: selectedResultIndex) { index in
                        if let index = index {
                            let result = searchResults[index]
                            scrollViewProxy.scrollTo(result.id, anchor: .top)
                        }
                    }
                }
                VStack(spacing: 0) {
                    if !searchText.isEmpty && !searchResults.isEmpty {
                        HStack {
                            Image(.countSearch)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 20, maxHeight: 20)
                                .padding(.trailing, 8)
                                .padding(.leading, 16)
                            
                            if let selectedIndex = selectedResultIndex {
                                Text("\(selectedIndex + 1) of \(searchResults.count)")
                                    .font(.subheadline)
                            }
                            
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, maxHeight: 44)
                        .background(Color(hex: "E6E8E5"))
                    }
                    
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
                            
                            if !messageText.isEmpty {
                                Button {
                                    guard !messageText.isEmpty else { return }
                                    saveMyMessage(messageText)
                                    messageText = ""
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
                        if let currentIndex = selectedResultIndex, currentIndex > 0 {
                            selectedResultIndex = currentIndex - 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    },
                    onNext: {
                        if let currentIndex = selectedResultIndex, currentIndex < searchResults.count - 1 {
                            selectedResultIndex = currentIndex + 1
                        } else if selectedResultIndex == nil {
                            selectedResultIndex = 0
                        }
                    }
                )
            }
        }
    }
    
    private func scrollToFirstMatch(_ scrollViewProxy: ScrollViewProxy) {
        if let firstMatch = messages.first(where: { $0.text.localizedCaseInsensitiveContains(searchText) }) {
            scrollViewProxy.scrollTo(firstMatch.id, anchor: .top)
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
    
    private func saveMyMessage(_ messageText: String) {
        // Check if the chat already exists for the current user and topic
        let userId = users.first?.id
        let fetchRequest = FetchDescriptor<ChatModelData>(
            predicate: #Predicate { $0.userId == userId && $0.topic == "Saved Messages" }
        )
        
        var chat: ChatModelData
        do {
            if let existingChat = try viewContext.fetch(fetchRequest).first {
                // Reuse existing chat
                chat = existingChat
            } else {
                // Create new chat if not found
                chat = ChatModelData(userId: userId, topic: "Saved Messages")
                viewContext.insert(chat)
            }
            
            // Create and insert the new message
            let newMessage = ChatMessageModelData(chatId: chat.id, text: messageText, isUser: true, isBookmarked: true)
            viewContext.insert(newMessage)
            
            // Save the context
            try viewContext.save()
            
            // Update the messages array and reset the input
            messages.append(newMessage)
        } catch {
            fatalError("Failed to save message or chat: \(error)")
        }
    }
    
    private func getSavedMessages() {
        let fetchDescriptor = FetchDescriptor<ChatMessageModelData>(
            predicate: #Predicate { $0.isBookmarked == true },
            sortBy: [SortDescriptor(\ChatMessageModelData.createdAt)]
        )
        do {
            let savedMessages = try viewContext.fetch(fetchDescriptor)
            messages = savedMessages
        } catch {
            fatalError("Failed to get messages: \(error)")
        }
    }
    
    private func removeSavedMessage(_ message: ChatMessageModelData) {
        // Toggle the bookmark status
        message.isBookmarked.toggle()
        
        // Remove the message from the messages array if it is no longer bookmarked
        if !message.isBookmarked {
            if let index = messages.firstIndex(of: message) {
                messages.remove(at: index)
            }
        }
        
        // Save the updated message to persist the change in the context
        do {
            try viewContext.save()
        } catch {
            fatalError("Failed to update message: \(error)")
        }
    }
}

#Preview {
    SavedMessagesView()
}
