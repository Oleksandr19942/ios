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
    
    @ObservedObject var viewModel = SecondOpinionApp().viewModel
    
    //TODO: fix it to query properly
    @State private var messageText: String = ""
    @State private var messages: [ChatMessageModelData] = []
    
    @State private var close: Bool = false
    
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ChatInterface()
                .onAppear() {
                    getSavedMessages()
                }
                .foregroundColor(.black)
                .navigationTitle("Saved Messages")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarBackground(Color.white, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button(action: { dismiss() }, label: {
                            HStack {
                                Image(.arrowLeft)
                                Text("Back")
                            }
                        })
                    }
                    
                }
        }
        .searchable(text: $searchText, placement: .automatic)
        .padding(.top, viewModel.isPlaying ? 29 : 0)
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
        VStack {
            ScrollView {
                VStack (){
                    ForEach(searchResults, id: \.self) { message in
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
                                Spacer()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            
            HStack {
                TextField("Message", text: $messageText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(.horizontal)
                    .frame(height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color("grey242"), lineWidth: 1)
                    )
                // Conditionally show the button if messageText is not empty
                if !messageText.isEmpty {
                    Button {
                        guard !messageText.isEmpty else { return }
                        saveMyMessage(messageText)
                        messageText = ""
                    } label: {
                        Image("send")
                    }
                    .transition(.opacity)  // Use opacity transition
                    .animation(.easeInOut(duration: 0.3), value: messageText.isEmpty) // Smooth animation
                }
            }
            .padding(.bottom, 16)
            .padding(.horizontal, 20)
        }
        .onTapGesture {
            self.hideKeyboard()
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
