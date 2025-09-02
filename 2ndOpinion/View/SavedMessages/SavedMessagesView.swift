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
                                          title: "MyNotes".localized,
                                          showButtonSaveChat: false,
                                          showCallButton: false,
                                          isSearchNextToTitle: false,
                                          openSideBar: { openSideBar?() },
                                          hideSearchButton: chatViewModel.savedItems.isEmpty
                        )
                    }
                }
                
                if chatViewModel.savedItems.isEmpty {
                    EmptyStatePlaceholderView(
                        imageName: "emptyStateNT",
                        title: "your_private_space_title".localized,
                        subtitle: "your_private_space_subtitle".localized,
                        buttonTitle: nil,
                        onAdd: nil
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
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
                        messages: [],
                        savedItems: chatViewModel.savedItems,
                        isSavedMessages: true,
                        sendMessageAction: {
                            saveMessage()
                        },
                        showFileOptions: false
                    )
                }
            }
            .onAppear {
                Task {
                    await chatViewModel.fetchSavedMessages(userID: userViewModel.user?.id ?? "")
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
    
    private func saveMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            print("No message text or chat selected")
            return
        }
        
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentDate = Date()
        
        let newNote = Note(
            id: UUID().uuidString,
            userId: userViewModel.user?.id ?? "", 
            content: currentMessageText,
            createdAt: Temporal.DateTime(currentDate),
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        Task {
            await chatViewModel.addSavedMessage(message: newNote)
            await chatViewModel.fetchSavedMessages(userID: userViewModel.user?.id ?? "")
            await MainActor.run {
                messageText = ""
            }
        }
    }
}

#Preview {
    SavedMessagesView(openSavedMessages: .constant(true))
}
