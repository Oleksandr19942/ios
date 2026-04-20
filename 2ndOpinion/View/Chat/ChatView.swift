//
//  ChatView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI

// MARK: - Constants

private enum ChatViewConstants {
    static let searchDebounceNanoseconds: UInt64 = 500_000_000
}

// MARK: - ChatView

struct ChatView: View {
    /// When false, MessageInputView hides with the same "expand/collapse" behavior as the iOS 26 tabbar search.
    var isMessageInputExpanded: Bool = true
    var showsBottomInput: Bool = true
    var trailingAccessoryIcon: ImageResource? = nil
    var trailingAccessoryAction: (() -> Void)? = nil
    // MARK: - Environment Objects
    
    @EnvironmentObject var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor

    // MARK: - State Properties
    @State private var selectedDocumentURLs: [URL] = []
    @State private var selectedImages: [UIImage] = []
    @State private var messageText: String = ""
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var showOptions = false
    @State private var isFilePickerPresented = false
    @State private var showPhotoPicker = false
    @State private var isChatListPresented = false
    @State private var hasPerformedInitialChatRefresh = false
    @Namespace private var accountOverlayNamespace

    // MARK: - Focus State
    
    @FocusState private var focusedField: Bool

    // MARK: - Body
    
    var body: some View {
        ZStack(alignment: .bottom) {
            chatScreen
            overlaysLayer
        }
    }
    
    // MARK: - Overlay Views
    
    @ViewBuilder
    private var overlaysLayer: some View {
        SummaryPopupsOverlay(summeryViewModel: summeryViewModel)
        GenerateSummaryButtonOverlay(chatViewModel: chatViewModel, summeryViewModel: summeryViewModel)
        AccountOverlayView(
            isShown: $navigationManager.showAccountView,
            namespace: accountOverlayNamespace,
            heroID: "accountOverlayHero"
        )
        if summeryViewModel.isUpdateSummary {
            SummaryUpdatingToastView(message:"updating_summary".localized)
                .padding(.bottom, 52)
        }
    }

    private var chatScreen: some View {
        ZStack(alignment: .topLeading) {
            VStack {
                ChatInterface(
                    chatViewModel: chatViewModel,
                    searchText: $searchText,
                    isSearchActive: $isSearchActive,
                    messageText: $messageText,
                    showOptions: $showOptions,
                    isFilePickerPresented: $isFilePickerPresented,
                    showPhotoPicker: $showPhotoPicker,
                    selectedDocumentURLs: $selectedDocumentURLs,
                    selectedImages: $selectedImages,
                    isChatListPresented: isChatListPresented,
                    selectedMainTab: .chat,
                    onSelectMainTab: switchMainSection,
                    onLeadingHeaderButtonTap: {
                        hideKeyboard()
                        focusedField = false
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
                            isChatListPresented = true
                        }
                    },
                    onTrailingHeaderButtonTap: {
                        withAnimation(.spring()) {
                            navigationManager.showAccountView = true
                        }
                    },
                    onCreateChatButtonTap: {
                        Task {
                            await createNewChat()
                        }
                    },
                    accountOverlayNamespace: accountOverlayNamespace,
                    accountOverlayHeroID: "accountOverlayHero",
                    isSavedMessages: false,
                    isMessageInputExpanded: isMessageInputExpanded,
                    showsBottomInput: showsBottomInput,
                    sendMessageAction: {
                        await sendMessage()
                    },
                    showFileOptions: true,
                    trailingAccessoryIcon: trailingAccessoryIcon,
                    trailingAccessoryAction: trailingAccessoryAction
                )
                .task {
                    guard !hasPerformedInitialChatRefresh else { return }
                    hasPerformedInitialChatRefresh = true
                    if !chatViewModel.skipNextRefreshChatData {
                        userViewModel.refreshChatData()
                    }
                    chatViewModel.skipNextRefreshChatData = false
                }
                .task(id: searchText) {
                    guard isSearchActive else { return }
                    try? await Task.sleep(nanoseconds: ChatViewConstants.searchDebounceNanoseconds)
                    guard !Task.isCancelled, let chatId = chatViewModel.chat?.id else { return }
                    await chatViewModel.searchChatMessages(chatId: chatId, query: searchText.isEmpty ? nil : searchText)
                }
                .onChange(of: networkMonitor.isConnected) { _, isConnected in
                    if isConnected { userViewModel.refreshChatData() }
                }
                .onChange(of: userViewModel.user?.id) { _, _ in
                    userViewModel.refreshChatData()
                }
                .onChange(of: userViewModel.user?.id) { _, newId in
                    if let id = newId {
                        summeryViewModel.startListening(userId: id)
                    } else {
                        summeryViewModel.stopListening()
                    }
                }
            }
            
            if isChatListPresented {
                ChatListView(
                    selectedItem: .chat,
                    onLeadingHeaderButtonTap: {},
                    onTrailingHeaderButtonTap: {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
                            isChatListPresented = false
                        }
                    },
                    shouldDismissOnChatSelection: true
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea()
                .transition(.move(edge: .leading))
                .zIndex(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onChange(of: isChatListPresented) { _, isPresented in
            navigationManager.isChatListPresentedInChat = isPresented
        }
        .onDisappear {
            navigationManager.isChatListPresentedInChat = false
        }
    }
    
    // MARK: - Actions

    @MainActor
    private func switchMainSection(to tab: ChatNotesSegmentedControl.Tab) {
        guard tab == .notes else { return }

        navigationManager.savedMessagesTrailingAccessoryIcon = trailingAccessoryIcon
        focusedField = false
        isSearchActive = false
        searchText = ""
        showOptions = false
        chatViewModel.isSelectingMessages = false
        chatViewModel.selectedMessageIDs.removeAll()
        summeryViewModel.hideSummaryPopups()
        hideKeyboard()
        navigationManager.navigate(to: .savedMessages)
    }

    @MainActor
    private func createNewChat() async {
        focusedField = false
        isSearchActive = false
        searchText = ""
        showOptions = false
        chatViewModel.isSelectingMessages = false
        chatViewModel.selectedMessageIDs.removeAll()
        summeryViewModel.hideSummaryPopups()
        hideKeyboard()

        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else { return }
        await chatViewModel.createAndSetupChat(for: userId)
    }
    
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
