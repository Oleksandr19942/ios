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
    @Binding var openSavedMessages: Bool
    var openSideBar: (() -> Void)?
    
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    
    @FocusState private var searchFieldIsFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack {
                    if isSearchActive {
                        SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                            .focused($searchFieldIsFocused)
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    searchFieldIsFocused = true
                                }
                            }
                    } else {
                        NavigationBarView(isSearching: $isSearchActive,
                                          searchText: $searchText,
                                          showMenu: $openSavedMessages,
                                          focuseField: .constant(false),
                                          showVoiceChatHeader: .constant(false),
                                          title: "My Notes",
                                          showButtonSaveChat: true,
                                          showCallButton: false,
                                          isSearchNextToTitle: false,
                                          openSideBar: {
                                                  openSideBar?()
                                          }
                        )
                    }
                }
                
                ChatInterface(
                    chatViewModel: chatViewModel,
                    searchText: $searchText,
                    isSearchActive: isSearchActive,
                    messageText: $messageText,
                    showOptions: .constant(false),
                    isFilePickerPresented: .constant(false),
                    showPhotoPicker: .constant(false),
                    selectedDocumentURLs: .constant([]),
                    selectedImages: .constant([]),
                    isAnimating: .constant(false),
                    messages: chatViewModel.bookmarkedMessages,
                    isSavedMessages: true,
                    sendMessageAction: {
                        saveMessage()
                    },
                    showFileOptions: false
                )
                .onAppear {
                    Task {
                        if chatViewModel.savedMessagesChat == nil {
                            await chatViewModel.getSavedMessagesChatOrCreate(userID: userViewModel.user?.id ?? "")
                        }
                        await chatViewModel.fetchSavedMessages()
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
