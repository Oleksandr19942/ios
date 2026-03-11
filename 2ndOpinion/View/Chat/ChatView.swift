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

// MARK: - Constants

private enum ChatViewConstants {
    static let sideBarWidth: CGFloat = 320
    static let sideBarBackgroundColor = Color(red: 234/255, green: 234/255, blue: 234/255)
    static let searchFocusDelay: TimeInterval = 0.1
    static let searchDebounceNanoseconds: UInt64 = 500_000_000
    static let minimumMessagesForSummary = 6
}

// MARK: - ChatView

struct ChatView: View {
    
    // MARK: - Environment Objects
    
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.modelContext) private var modelContext

    // MARK: - State Properties
    
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var isSearching = false
    @State private var showOptions = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var showVoiceChatHeader = false
    @State private var navigationPath = NavigationPath()
    @State private var showDeletePopup = false
    @State private var selectedChatForDeletion: ChatData?
    @State private var showRenamePopup = false
    @State private var selectedChatForRename: ChatData?

    // MARK: - Focus State
    
    @FocusState private var searchFieldIsFocused: Bool
    @FocusState private var focusedField: Bool

    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            AnimatedSideBar(
                rotatesWhenExpands: false,
                disableInteraction: true,
                movesContentWithMenu: false,
                sideMenuWidth: chatViewModel.expandSideBarToFullWidth ? UIScreen.main.bounds.width : ChatViewConstants.sideBarWidth,
                cornerRadius: 0,
                onSwipeLeft: {
                    hideKeyboard()
                    focusedField = false
                    chatViewModel.isSelectingMessages = false
                    summeryViewModel.hideSummaryPopups()
                    isSearchActive = false
                },
                showMenu: $chatViewModel.showMenu
            ) { _ in
                SideBarContentHost {
                    NavigationStack(path: $navigationPath) {
                        currentScreen
                            .navigationDestination(for: Route.self) { destination in
                                screenView(for: destination)
                            }
                    }
                }
            }
            menuView: { _ in
                if let user = userViewModel.user {
                    SideBarProfile(
                        userViewModel: userViewModel,
                        chatViewModel: chatViewModel,
                        user: user,
                        closeMenu: { navigationTo in
                            chatViewModel.showMenu = false
                            navigationManager.navigate(to: navigationTo)
                        },
                        selectedItem: $navigationManager.activeRoute,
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
                    .fill(ChatViewConstants.sideBarBackgroundColor)
            }
            overlaysLayer
        }
    }
    
    // MARK: - Overlay Views
    
    @ViewBuilder
    private var overlaysLayer: some View {
        SummaryPopupsOverlay(summeryViewModel: summeryViewModel)
        GenerateSummaryButtonOverlay(chatViewModel: chatViewModel, summeryViewModel: summeryViewModel)
        DeletePopupOverlay(chatViewModel: chatViewModel, isShown: $showDeletePopup, selectedChat: selectedChatForDeletion, userId: userViewModel.activeAccount?.id) {
            chatViewModel.forceFullWidthSidebar = false
        }
        RenamePopupOverlay(isShown: $showRenamePopup, selectedChat: selectedChatForRename, chatViewModel: chatViewModel) {
            chatViewModel.forceFullWidthSidebar = false
        }
        AccountOverlayView(isShown: $navigationManager.showAccountView)
        if summeryViewModel.isUpdateSummary {
            SummaryUpdatingToastView(message:"updating_summary".localized)
                .padding(.bottom, 52)
        }
    }

    // MARK: - Screen Navigation
    
    @ViewBuilder
    private var currentScreen: some View {
        screenView(for: navigationManager.activeRoute)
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
                    navigationManager.navigate(to: .chat)
                }
            )
        case .soapNotes:
            SoapNotesView(
                openSideBar: { chatViewModel.showMenu = true },
                openDetails: { summary, openInEditMode in
                    navigationPath.append(Route.soapNoteDetails(id: summary.id, openInEditMode: openInEditMode))
                }
            )
        case .soapNoteDetails(let id, let openInEditMode):
            if let summary = summeryViewModel.allSummaries.first(where: { $0.id == id }) {
                SoapNoteDetailsView(
                    summery: summary,
                    summeryViewModel: summeryViewModel,
                    openInEditMode: openInEditMode
                )
            } else {
                SoapNotesView(
                    openSideBar: { chatViewModel.showMenu = true },
                    openDetails: { summary, openInEditMode in
                        navigationPath.append(Route.soapNoteDetails(id: summary.id, openInEditMode: openInEditMode))
                    }
                )
            }
        case .library:
            FilesView(openSideBar: { chatViewModel.showMenu = true })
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
                        DispatchQueue.main.asyncAfter(deadline: .now() + ChatViewConstants.searchFocusDelay) {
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
                        if chatViewModel.messagesData.count < ChatViewConstants.minimumMessagesForSummary {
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
                isSavedMessages: false,
                sendMessageAction: {
                    await sendMessage()
                },
                showFileOptions: true
            )
            .task {
                if !chatViewModel.skipNextRefreshChatData {
                    userViewModel.refreshChatData()
                }
                chatViewModel.skipNextRefreshChatData = false
            }
            .task(id: searchText) {
                try? await Task.sleep(nanoseconds: ChatViewConstants.searchDebounceNanoseconds)
                guard !Task.isCancelled, let chatId = chatViewModel.chat?.id else { return }
                await chatViewModel.searchChatMessages(chatId: chatId, query: searchText.isEmpty ? nil : searchText)
            }
            .onChange(of: isSearchActive) { _, newValue in
                searchFieldIsFocused = newValue
            }
            .onChange(of: networkMonitor.isConnected) { _, isConnected in
                if isConnected { userViewModel.refreshChatData() }
            }
            .onChange(of: userViewModel.user?.id) { _, _ in
                userViewModel.refreshChatData()
            }
            .onChange(of: userViewModel.user?.id) { _, newId in
                if let id = newId {
                    chatViewModel.startChatModelListening(userId: id)
                    summeryViewModel.startListening(userId: id)
                } else {
                    chatViewModel.stopChatModelListening()
                    summeryViewModel.stopListening()
                }
            }
        }
    }
    
    // MARK: - Actions
    
    @MainActor
    private func sendMessage() async {
        guard let chatId = chatViewModel.chat?.id,
              let userId = userViewModel.user?.id else {
            return
        }
        let currentMessageText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        messageText = ""

        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let uploadedSignedFileUrls = fileUploadViewModel.uploadedSignedFileUrl.map { $0.absoluteString }
        let uploadedMetadataByPath = fileUploadViewModel.uploadedMetadataByPath
        let attachedFiles = makeAttachedFileReferences(
            uploadedFileUrls: uploadedFileUrls,
            uploadedSignedFileUrls: uploadedSignedFileUrls,
            uploadedMetadataByPath: uploadedMetadataByPath
        )
        let messageToSend: String? = currentMessageText.isEmpty ? nil : currentMessageText
        let selectedMedicalIds = medicalRecordsViewModel.selectedMedicalRecordIds.compactMap { $0 }

        guard messageToSend != nil || !uploadedFileUrls.isEmpty || !selectedMedicalIds.isEmpty else {
            return
        }

        let filesToSend: [CustomDataFilesType]? = uploadedFileUrls.isEmpty
            ? nil
            : uploadedFileUrls.map(makeChatAttachment)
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
            files: filesToSend,
            links: nil,
            originalId: originalId
        )
        chatViewModel.messagesData.append(localMessage)

        if !uploadedFileUrls.isEmpty {
            fileListViewModel.appendUploadedFiles(
                urls: uploadedFileUrls,
                userId: userId,
                chatId: chatId,
                createdAt: currentDate,
                uploadedMetadataByPath: uploadedMetadataByPath
            )
        }
        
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

            await chatViewModel.sendMessageStream(
                chatId: chatId,
                message: currentMessageText,
                userId: userId,
                files: uploadedSignedFileUrls.isEmpty ? (uploadedFileUrls.isEmpty ? nil : uploadedFileUrls) : uploadedSignedFileUrls,
                attachedFiles: attachedFiles,
                localDocumentURLs: selectedDocumentURLs,
                medicalRecords: selectedMedicalIds,
                originalId: originalId
            )
        }
        await chatViewModel.persistMessagesToLocal([localMessage])
        await chatViewModel.saveMessageToDatabase(localMessage.toChatMessage())
        fileUploadViewModel.clearUploadedState()
    }

    private func makeChatAttachment(from urlString: String) -> CustomDataFilesType {
        let fileName = URL(string: urlString)?.lastPathComponent

        return CustomDataFilesType(
            link: urlString,
            name: fileName,
            type: FileTypeResolver.mimeType(from: urlString),
            kind: FileTypeResolver.fileKind(from: urlString)
        )
    }

    private func makeAttachedFileReferences(
        uploadedFileUrls: [String],
        uploadedSignedFileUrls: [String],
        uploadedMetadataByPath: [String: UploadedFileMetadata]
    ) -> [AIAttachedFileReference] {
        uploadedFileUrls.enumerated().map { index, persistentPath in
            let accessURL = index < uploadedSignedFileUrls.count ? uploadedSignedFileUrls[index] : persistentPath
            let metadata = uploadedMetadataByPath[persistentPath]
            let fallbackName = URL(string: persistentPath)?.lastPathComponent
                ?? URL(string: accessURL)?.lastPathComponent
                ?? persistentPath

            return AIAttachedFileReference(
                persistentPath: persistentPath,
                accessURL: accessURL,
                name: metadata?.name ?? fallbackName,
                fileSize: metadata?.fileSize
            )
        }
    }
}

// MARK: - Preview

#Preview {
    ChatView()
}
