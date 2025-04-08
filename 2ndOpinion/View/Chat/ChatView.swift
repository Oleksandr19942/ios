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

struct ChatView: View {
    @StateObject var healthKitManager = HealthKitManager.shared
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var showMenu: Bool = false
    @State private var openUserProfile = false
    @State private var openSavedMessages = false
    @State private var openMedicalRecordsView = false
    @State private var openSourcesView = false
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var showScrollButton = false
    @State private var isAnimating: Bool = false
    @State private var isUserScrollingUp: Bool = false
    @State private var focuseField = false
    @State private var showOptions = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var scrollOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var scrollOffsetBottom: CGFloat = 0
    @State private var initialOffset: CGFloat = 0
    @State private var dragOffset: CGFloat = 0
    @State private var selectedResultIndex: Int?
    @State private var isShowingToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .copy
    
    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focuseField1: Bool
    
    var body: some View {
        ZStack {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                sideMenuWidth: 320,
                cornerRadius: 0,
                onSwipeLeft: {
                    focuseField1 = false
                },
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
                                                  focuseFieldKeabord: _focuseField1,
                                                  title: "2ND Opinion",
                                                  showButtonSaveChat: false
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
                                //                                focuseField1: $focuseField1,
                                isAnimating: $isAnimating
                            )
                            .onAppear {
                                Task {
                                    await userViewModel.fetchAssociatedAccounts()
                                    if let user = userViewModel.user {
                                        await chatViewModel.getChatByUserID(user.id)
                                        if let chat = chatViewModel.chat {
                                            print("Chat loaded successfully: \(chat.id)")
                                            await chatViewModel.fetchMessagesForChat(chatId: chat.id)
                                            chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
                                        } else {
                                            print("Failed to load chat for user: \(user.id)")
                                        }
                                    } else {
                                        print("User data is not available")
                                    }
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
                        case .medicalRecords:
                            openMedicalRecordsView = true
                        case .sources:
                            openSourcesView = true
                        }
                    })
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234 / 255, green: 234 / 255, blue: 234 / 255))
            }
            
            DraggableOverlay(isOpen: $openUserProfile) {
                if let user = userViewModel.user {
                    UserProfile(openUserProfile: $openUserProfile, user: user)
                }
            }
            
            DraggableOverlay(isOpen: $openMedicalRecordsView) {
                MedicalRecordsView(openMedecalRecordsView: $openMedicalRecordsView)
            }
            
            DraggableOverlay(isOpen: $openSavedMessages) {
                SavedMessagesView(openSavedMessages: $openSavedMessages)
            }
            
            DraggableOverlay(isOpen: $openSourcesView) {
                SourcesView(openSourcesView: $openSourcesView)
            }
        }
        .animation(.easeInOut, value: openUserProfile || openMedicalRecordsView || openSavedMessages || openSourcesView)
    }
}

#Preview {
    ChatView()
}
