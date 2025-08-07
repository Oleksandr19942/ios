//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI
import PhotosUI
import Amplify
import UniformTypeIdentifiers
import FileProvider

enum ActiveScreen {
    case chat
    case savedMessages
    case medicalRecords
    case sources
    case soapNotes
}

struct ChatView: View {
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var showMenu: Bool = false
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var isAnimating: Bool = false
    @State private var focuseField = false
    @State private var showOptions = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showVoiceChatHeader = false

    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    @State private var activeScreen: ActiveScreen = .chat
    
    var selectedNavigationTo: NavigationTo {
        switch activeScreen {
        case .chat: return .chat
        case .savedMessages: return .savedMessages
        case .medicalRecords: return .medicalRecords
        case .sources: return .sources
        case .soapNotes: return .soapNotes
        }
    }

    var body: some View {
        ZStack {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                sideMenuWidth: 320,
                cornerRadius: 0,
                onSwipeLeft: {
                    hideKeyboard()
                    focuseField1 = false
                },
                showMenu: $showMenu
            ) { _ in
                NavigationStack {
                    ZStack {
                        switch activeScreen {
                        case .chat:
                            VStack {
                                if showVoiceChatHeader {
                                    VoiceChatHeaderView(showVoiceChatHeader: $showVoiceChatHeader)
                                }
                                if isSearchActive {
                                    SearchBarView(searchText: $searchText, isSearching: $isSearching, isSearchActive: $isSearchActive)
                                        .focused($searchFieldIsFocused)
                                        .onAppear {
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                searchFieldIsFocused = true
                                            }
                                        }
                                    Spacer()
                                } else {
                                    NavigationBarView(
                                        isSearching: $isSearchActive,
                                        searchText: $searchText,
                                        showMenu: $showMenu,
                                        focuseField: $focuseField,
                                        showVoiceChatHeader: $showVoiceChatHeader,
                                        focuseFieldKeabord: _focuseField1,
                                        title: chatViewModel.isSelectingMessages
                                            ? (chatViewModel.selectedMessageIDs.isEmpty ? "Select message" : "\(chatViewModel.selectedMessageIDs.count) Selected")
                                            : "2ND Opinion",
                                        showButtonSaveChat: false,
//                                        showCallButton: true,
                                        showCallButton: false,
                                        isSearchNextToTitle: true,
                                        showCancelButton: chatViewModel.isSelectingMessages,
                                        onCancelSelect: {
                                            chatViewModel.isSelectingMessages = false
                                            chatViewModel.selectedMessageIDs.removeAll()
                                        }
                                    )
                                    Spacer()
                                }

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
                                    isAnimating: $isAnimating,
                                    messages: chatViewModel.messages,
                                    savedItems: [],
                                    isSavedMessages: false,
                                    sendMessageAction: {
                                        await sendMessage()
                                    },
                                    showFileOptions: true
                                )
                                .onAppear {
                                    Task {
                                        await userViewModel.fetchAssociatedAccounts()
                                        if let user = userViewModel.user {
                                            await chatViewModel.getChatByUserID(user.id)
                                            if let chat = chatViewModel.chat {
                                                await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                                                chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
                                            }
                                        }
                                    }
                                }
                                .onChange(of: searchText) { newValue in
                                    if let chatId = chatViewModel.chat?.id {
                                        Task {
                                            await chatViewModel.searchChatMessages(chatId: chatId, query: newValue.isEmpty ? nil : newValue)
                                        }
                                    }
                                }
                                .onChange(of: isSearchActive) { newValue in
                                    searchFieldIsFocused = newValue
                                }
                            }

                        case .savedMessages:
                            SavedMessagesView(
                                openSavedMessages: .constant(false),
                                openSideBar: { showMenu = true }
                            )

                        case .medicalRecords:
                            MedicalRecordsView(
                                openMedecalRecordsView: .constant(false),
                                openSideBar: { showMenu = true },
                                onExploreAIComplete: {
                                    activeScreen = .chat
                                }
                            )
                        case .sources:
                            SourcesView(
                                openSourcesView: .constant(false),
                                openSideBar: { showMenu = true }
                            )
                        case .soapNotes:
                            SoapNotesView(
                                openSideBar: { showMenu = true }
                            )
                        }
                    }
                }
            }
            menuView: { _ in
                if let user = userViewModel.user {
                    SideBarProfile(
                        user: user,
                        closeMenu: { navigationTo in
                            withAnimation {
                                showMenu = false
                            }
                            switch navigationTo {
                            case .chat:
                                activeScreen = .chat
                            case .savedMessages:
                                activeScreen = .savedMessages
                            case .medicalRecords:
                                activeScreen = .medicalRecords
                            case .profile: break
                            case .sources:
                                activeScreen = .sources
                            case .soapNotes:
                                activeScreen = .soapNotes
                            }
                        }, selectedItem: Binding(
                            get: { selectedNavigationTo },
                            set: { navigationTo in
                                switch navigationTo {
                                case .chat:
                                    activeScreen = .chat
                                case .savedMessages:
                                    activeScreen = .savedMessages
                                case .medicalRecords:
                                    activeScreen = .medicalRecords
                                case .profile: break
                                case .sources:
                                    activeScreen = .sources
                                case .soapNotes:
                                    activeScreen = .soapNotes
                                }
                            }), openUserProfile: $userViewModel.openUserProfile)
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234/255, green: 234/255, blue: 234/255))
            }
        }
        .sheet(isPresented: $userViewModel.openUserProfile) {
            if let user = userViewModel.user {
                UserProfile(openUserProfile: $userViewModel.openUserProfile, user: user)
            }
        }
    }
    
    private func sendMessage() async {
        guard let chatId = chatViewModel.chat?.id, let userId = userViewModel.user?.id else {
            print("No chat selected or user ID is missing")
            return
        }
        
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        DispatchQueue.main.async {
            messageText = ""
        }
        
        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let messageToSend: String? = currentMessageText.isEmpty ? nil : currentMessageText
        let selectedMedicalIds = medicalRecordsViewModel.selectedMedicalRecordIds.compactMap { $0 }
        
        if messageToSend == nil && uploadedFileUrls.isEmpty && medicalRecordsViewModel.selectedMedicalRecordIds.isEmpty {
            print("No message or files to send")
            return
        }
        
        let filesToSend: [customFilesType]? = uploadedFileUrls.isEmpty ? nil : uploadedFileUrls.map { customFilesType(link: $0) }
        
        let currentDate = Date()
        let newMessage = ChatMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: "",
            content: messageToSend,
            medicalRecords: selectedMedicalIds,
            isUser: true,
            files: filesToSend,
            updatedAt: Temporal.DateTime(currentDate)
        )
        
        chatViewModel.messages.append(newMessage)
        
        Task {
            await chatViewModel.sendMessage(
                chatId: chatId,
                message: currentMessageText,
                userId: userId,
                files: uploadedFileUrls.isEmpty ? nil : uploadedFileUrls,
                medicalRecords: selectedMedicalIds
            )
        }
        
        //        await withTaskGroup(of: Void.self) { group in
        //            group.addTask(priority: .background) {
        //                print("Background task started")
        //                await chatViewModel.sendMessage(
        //                    chatId: chatId,
        //                    message: currentMessageText,
        //                    userId: userId,
        //                    files: uploadedFileUrls
        //                )
        //                print("Background task completed")
        //            }
        //        }
        
        fileUploadViewModel.uploadedFileUrl.removeAll()
    }
}

#Preview {
    ChatView()
}
