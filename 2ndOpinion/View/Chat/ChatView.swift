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
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext

    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var isAnimating: Bool = false
    @State private var showOptions = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showVoiceChatHeader = false
    @State private var activeScreen: Route = .chat
    @State private var navigationPath = NavigationPath()
    @State private var showDeletePopup = false
    @State private var selectedChatForDeletion: Chat?
    @State private var showRenamePopup = false
    @State private var selectedChatForRename: Chat?

    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focusedField: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                sideMenuWidth: chatViewModel.expandSideBarToFullWidth ? UIScreen.main.bounds.width : 320,
                cornerRadius: 0,
                onSwipeLeft: {
                    hideKeyboard()
                    focusedField = false
                    chatViewModel.isSelectingMessages = false
                    summeryViewModel.hideSummaryPopups()
                },
                showMenu: $chatViewModel.showMenu
            ) { _ in
                NavigationStack(path: $navigationPath) {
                    currentScreen
                        .navigationDestination(for: Route.self) { destination in
                            screenView(for: destination)
                        }
                }
            }
            menuView: { _ in
                if let user = userViewModel.user {
                    SideBarProfile(
                        user: user,
                        closeMenu: { navigationTo in
                            withAnimation {
                                chatViewModel.showMenu = false
                            }
                            activeScreen = navigationTo
                        },
                        selectedItem: $activeScreen,
                        onRequestDeleteChat: { chat in
                            hideKeyboard()
                            chatViewModel.forceFullWidthSidebar = true
                            selectedChatForDeletion = chat
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                showDeletePopup = true
                            }
                        },
                        onRequestRenameChat: { chat in
                            selectedChatForRename = chat
                            chatViewModel.forceFullWidthSidebar = true
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                showRenamePopup = true
                            }
                        },
                        onAccountTap: { 
                            withAnimation(.spring()) {
                                navigationManager.showAccountView = true
                            }
                        }
                    )
                }
            }
            background: {
                Rectangle()
                    .fill(Color(red: 234/255, green: 234/255, blue: 234/255))
            }
            
            if summeryViewModel.showSummaryPopupUnavailable {
                SummaryPopOpView(style: .unavailable, isShown: $summeryViewModel.showSummaryPopupUnavailable)
            }
            
            if summeryViewModel.showSummaryPopupInformation {
                SummaryPopOpView(style: .information, isShown: $summeryViewModel.showSummaryPopupInformation)
            }
            
            if chatViewModel.isSelectingMessages {
                GenerateSummaryButton(isEnabled: chatViewModel.selectedMessageIDs.count >= 3, action: {
                    Task {
                        do {
                            withAnimation {
                                chatViewModel.isSelectingMessages = false
                                summeryViewModel.showSummaryPopupInformation = false
                            }
                            if let chatId = chatViewModel.chat?.id {
                                let selectedIDs = chatViewModel.selectedMessageIDs
                                try await summeryViewModel.fetchSummeryInChat(chatId: chatId, messagesId: selectedIDs)
                            }
                            chatViewModel.selectedMessageIDs.removeAll()
                        } catch {
                            print("❌ Summary fetch failed:", error.localizedDescription)
                        }
                    }
                })
            }
            if showDeletePopup {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .blur(radius: 2)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showDeletePopup = false
                        }
                    }
                    .transition(.opacity)

                VStack {
                    Spacer()
                    ActionConfirmationPopup(
                        type: .delete,
                        title: "Delete conversation?".localized,
                        message: "This action can’t be undone. Are you sure you want to delete this conversation?".localized,
                        confirmTitle: "Delete".localized,
                        confirmBackground: .backgroundRed,
                        onConfirm: {_ in 
                            guard let chatToDelete = selectedChatForDeletion,
                                  let createdUserID = userViewModel.activeAccount?.id else { return }

                            Task {
                                await chatViewModel.deleteChatHandling(chatToDelete, createdUserID: createdUserID)
                            }

                            withAnimation(.easeInOut(duration: 0.25)) {
                                showDeletePopup = false
                            }
                            chatViewModel.forceFullWidthSidebar = false
                        },
                        onCancel: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                showDeletePopup = false
                            }
                            chatViewModel.forceFullWidthSidebar = false
                        }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .ignoresSafeArea(edges: .bottom)
            }
            
            if showRenamePopup {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .blur(radius: 2)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showRenamePopup = false
                        }
                    }
                    .transition(.opacity)
                
                VStack {
                    ActionConfirmationPopup(
                        type: .rename,
                        title: "Rename conversation".localized,
                        message: nil,
                        confirmTitle: "Save changes".localized,
                        confirmBackground: .blue43,
                        onConfirm: { newName in
                            guard let chat = selectedChatForRename,
                                  let newName = newName,
                                  !newName.isEmpty else {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    showRenamePopup = false
                                }
                                chatViewModel.forceFullWidthSidebar = false
                                return
                            }
                            
                            Task {
                                await chatViewModel.updateChatTopic(chatId: chat.id, newTopic: newName)
                            }

                            withAnimation(.easeInOut(duration: 0.25)) {
                                showRenamePopup = false
                            }
                            chatViewModel.forceFullWidthSidebar = false
                        },
                        onCancel: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                showRenamePopup = false
                            }
                            chatViewModel.forceFullWidthSidebar = false
                        }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .ignoresSafeArea(edges: .bottom)
            }
            if navigationManager.showAccountView {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            navigationManager.showAccountView = false
                        }
                    }
                
                VStack {
                    AccountView(isPresented: $navigationManager.showAccountView)
                        .opacity(navigationManager.showAccountView ? 1 : 0)
                        .animation(.easeInOut(duration: 0.45), value: navigationManager.showAccountView)
                    
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    // MARK: - Active screen rendering
    @ViewBuilder
    private var currentScreen: some View {
        screenView(for: activeScreen)
    }

    @ViewBuilder
    private func screenView(for destination: Route) -> some View {
        switch destination {
        case .chat:
            chatScreen
        case .savedMessages:
            SavedMessagesView(
                openSavedMessages: .constant(false),
                openSideBar: { chatViewModel.showMenu = true }
            )
        case .medicalRecords:
            MedicalRecordsView(
                openMedecalRecordsView: .constant(false),
                openSideBar: { chatViewModel.showMenu = true },
                onExploreAIComplete: {
                    activeScreen = .chat
                }
            )
        case .sources:
            SourcesView(
                openSideBar: { chatViewModel.showMenu = true }
            )
        case .soapNotes:
            SoapNotesView(openSideBar: { chatViewModel.showMenu = true })
        default:
            EmptyView()
        }
    }

    // MARK: - Chat Screen
    private var chatScreen: some View {
        VStack {
            if showVoiceChatHeader {
                VoiceChatHeaderView(showVoiceChatHeader: $showVoiceChatHeader)
            }

            if isSearchActive {
                SearchBarView(searchText: $searchText, isSearching: .constant(false), isSearchActive: $isSearchActive)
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
                    showMenu: $chatViewModel.showMenu,
                    focusedField: .constant(false),
                    showVoiceChatHeader: $showVoiceChatHeader,
                    focusedFieldKeabord: _focusedField,
                    title: chatViewModel.isSelectingMessages
                            ? "Summary generation".localized
                            : "new_chat".localized,
                    showButtonSaveChat: false,
                    showCallButton: false,
                    isSearchNextToTitle: true,
                    showCancelButton: chatViewModel.isSelectingMessages,
                    onCancelSelect: {
                        chatViewModel.isSelectingMessages = false
                        chatViewModel.selectedMessageIDs.removeAll()
                    },
                    onGenerateSummary: {
                        if chatViewModel.messagesData.count < 6 {
                            withAnimation {
                                summeryViewModel.showSummaryPopupInformation = false
                                summeryViewModel.showSummaryPopupUnavailable = true
                            }
                        } else {
                            withAnimation {
                                summeryViewModel.showSummaryPopupUnavailable = false
                                chatViewModel.isSelectingMessages = true
                                summeryViewModel.showInformationPopupOnce()
                            }
                        }
                    },
                    showGenerateSummaryButton: true,
                    useChatTopicAsTitle: true,
                    showSearchForTopicOnly: true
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
                messages: chatViewModel.messagesData,
                savedItems: [],
                isSavedMessages: false,
                sendMessageAction: {
                    await sendMessage()
                },
                showFileOptions: true
            )
            .task { userViewModel.refreshChatData() }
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
            .onChange(of: networkMonitor.isConnected) { isConnected in
                if isConnected { userViewModel.refreshChatData() }
            }
            .onChange(of: userViewModel.user?.id) { userViewModel.refreshChatData() }
        }
    }
    
    private func sendMessage() async {
        guard let chatId = chatViewModel.chat?.id,
              let userId = userViewModel.user?.id else {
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

        if messageToSend == nil &&
           uploadedFileUrls.isEmpty &&
           medicalRecordsViewModel.selectedMedicalRecordIds.isEmpty {
            print("No message or files to send")
            return
        }

        let filesToSend: [customFilesType]? = uploadedFileUrls.isEmpty
            ? nil
            : uploadedFileUrls.map { customFilesType(link: $0) }
        let originalId = UUID().uuidString
        let currentDate = Date()
        summeryViewModel.hideSummaryPopups()
        let localMessage = ChatDataMessage(
            id: UUID().uuidString,
            chatId: chatId,
            userId: userId,
            content: messageToSend,
            medicalRecords: selectedMedicalIds,
            isUser: true,
            likeStatus: nil,
            isBookmarked: false,
            createdAt: currentDate,
            files: filesToSend?.map { CustomDataFilesType(link: $0.link) },
            links: nil,
            originalId: originalId
        )
        chatViewModel.messagesData.append(localMessage)
        
        var taskID: UIBackgroundTaskIdentifier = .invalid
        var isTaskEnded = false
        let isTaskEndedQueue = DispatchQueue(label: "com.2ndOpinion.isTaskEndedQueue")

        taskID = UIApplication.shared.beginBackgroundTask(withName: "SendMessage") {
            chatViewModel.endBackgroundTaskSafely(taskID: &taskID, isTaskEnded: &isTaskEnded, queue: isTaskEndedQueue)
        }

        Task { @MainActor in
            defer {
                chatViewModel.endBackgroundTaskSafely(taskID: &taskID, isTaskEnded: &isTaskEnded, queue: isTaskEndedQueue)
            }

            await chatViewModel.sendMessage(
                chatId: chatId,
                message: currentMessageText,
                userId: userId,
                files: uploadedFileUrls.isEmpty ? nil : uploadedFileUrls,
                medicalRecords: selectedMedicalIds,
                originalId: originalId
            )
        }
        fileUploadViewModel.uploadedFileUrl.removeAll()
    }
}

#Preview {
    ChatView()
}
