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
    @EnvironmentObject var noteViewModel: NoteViewModel
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @Binding var openSavedMessages: Bool
    var openSideBar: (() -> Void)?
    
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showOptions = false
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    
    @FocusState private var focusedField: ChatFocusField?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack {
                    if isSearchActive {
                        SearchBarView(searchText: $searchText,
                                      isSearching: $isSearching,
                                      isSearchActive: $isSearchActive)
                        .focused($focusedField, equals: .savedMessages)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                focusedField = .savedMessages
                            }
                        }
                    } else {
                        NavigationBarView(isSearching: $isSearchActive,
                                          searchText: $searchText,
                                          showMenu: $openSavedMessages,
                                          focusedField: .constant(false),
                                          showVoiceChatHeader: .constant(false),
                                          title: "Notes".localized,
                                          showButtonSaveChat: false,
                                          showCallButton: false,
                                          isSearchNextToTitle: false,
                                          openSideBar: { openSideBar?() },
                                          hideSearchButton: chatViewModel.savedItems.isEmpty,
                                          showGenerateSummaryButton: false
                        )
                    }
                }
                
                ZStack {
                    if chatViewModel.savedItems.isEmpty {
                        VStack {
                            EmptyStatePlaceholderView(
                                imageName: "emptyStateNT",
                                title: "your_private_space_title".localized,
                                subtitle: "your_private_space_subtitle".localized,
                                buttonTitle: nil,
                                onAdd: nil
                            )
                            .padding(.horizontal, 8)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                showOptions = false
                                self.hideKeyboard()
                            }
                            
                            MessageInputView(
                                messageText: $messageText,
                                showOptions: $showOptions,
                                isFilePickerPresented: $isFilePickerPresented,
                                showPhotoPicker: $showPhotoPicker,
                                selectedFiles: $selectedDocumentURLs,
                                selectedImages: $selectedImages,
                                focusedField: $focusedField,
                                isSearchActive: false,
                                isAnimating: false,
                                sendMessage: {
                                    saveMessage()
                                },
                                showOptionsFileButton: true,
                                showToast: { _, _ in },
                                isSavedMessages: true
                            )
                        }
                        .transition(.opacity.combined(with: .scale))
                    } else {
                        ChatInterface(
                            chatViewModel: chatViewModel,
                            searchText: $searchText,
                            isSearchActive: isSearchActive,
                            messageText: $messageText,
                            showOptions: $showOptions,
                            isFilePickerPresented: $isFilePickerPresented,
                            showPhotoPicker: $showPhotoPicker,
                            selectedDocumentURLs: $selectedDocumentURLs,
                            selectedImages: $selectedImages,
                            isAnimating: .constant(false),
                            messages: [],
                            savedItems: chatViewModel.savedItems,
                            isSavedMessages: true,
                            sendMessageAction: {
                                saveMessage()
                            },
                            showFileOptions: true
                        )
                        .transition(.opacity)
                        .defaultScrollAnchor(.bottom)
                    }
                }
                .animation(.easeInOut, value: chatViewModel.savedItems.isEmpty)
            }
            .onAppear {
                Task {
                    await chatViewModel.fetchSavedMessages(userID: userViewModel.user?.id ?? "")
                }
            }
            .task(id: searchText) {
                try? await Task.sleep(nanoseconds: 500 * 1_000_000)
                guard !Task.isCancelled, let userId = userViewModel.user?.id else { return }
                await noteViewModel.searchNotes(query: searchText.isEmpty ? nil : searchText, userId: userId, limit: nil)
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
        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let filesToSend: [customFilesType]? = uploadedFileUrls.isEmpty
            ? nil
            : uploadedFileUrls.map { customFilesType(link: $0) }
        
        let newNote = Note(
            id: UUID().uuidString,
            userId: userViewModel.user?.id ?? "",
            content: currentMessageText,
            updatedAt: Temporal.DateTime(currentDate)
//            files: filesToSend?.map { CustomDataFilesType(link: $0.link) },
        )
        
        Task {
            guard let userID = userViewModel.user?.id else {
                return
            }
            await chatViewModel.addSavedMessage(message: newNote, userID: userID)
            await MainActor.run { messageText = "" }
        }
    }
}

#Preview {
    SavedMessagesView(openSavedMessages: .constant(true))
}
