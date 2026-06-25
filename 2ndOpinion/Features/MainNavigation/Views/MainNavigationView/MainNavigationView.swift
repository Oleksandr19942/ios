//
//  MainNavigationView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 16.03.2026.
//


import SwiftUI
import Amplify
import FirebaseCrashlytics

struct MainTabContainerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var summaryViewModel: SummaryViewModel
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var navigationManager: NavigationService
    @EnvironmentObject private var fileUploadViewModel: FileUploadViewModel
    @EnvironmentObject private var fileListViewModel: FileListViewModel
    @EnvironmentObject private var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject private var pushManager: PushService
    @Environment(NetworkMonitor.self) private var networkMonitor
    @StateObject private var fcmTokenService = FCMTokenService()
    let opensOnSearch: Bool
    @State private var selectedTab: MainTab = .profile
    @State private var modernSelection: ModernTabSelection
    @State private var accessoryMessageText = ""
    @State private var accessoryShowOptions = false
    @State private var accessoryIsFilePickerPresented = false
    @State private var accessoryShowPhotoPicker = false
    @State private var accessorySelectedFiles: [URL] = []
    @State private var accessorySelectedImages: [UIImage] = []
    @State private var savedMessageText = ""
    @State private var savedMessageShowOptions = false
    @State private var savedMessageIsFilePickerPresented = false
    @State private var savedMessageShowPhotoPicker = false
    @State private var savedMessageSelectedFiles: [URL] = []
    @State private var savedMessageSelectedImages: [UIImage] = []
    @State private var shouldSkipNextSearchChatCreation = false
    @State private var isMessageInputExpanded = false
    @State private var previousTabBarHiddenAppearance: Bool?
    @State private var isKeyboardVisible = false
    @State private var inputExpansionTransitionToken = 0
    @FocusState private var accessoryFocusedField: ChatFocusField?
    @FocusState private var savedMessageFocusedField: ChatFocusField?

    private let tabBarHeight: CGFloat = 64
    private let tabBarBottomPadding: CGFloat = -8
    private let messageInputExpandAnimationDuration: TimeInterval = 0.35
    private let messageInputCollapseAnimationDuration: TimeInterval = 0.43

    private var blurBackdropHeight: CGFloat {
        UIApplication.bottomSafeAreaInset + 96
    }

    private var isSummaryToastVisible: Bool {
        summaryViewModel.isDeletingSummary || summaryViewModel.isUpdateSummary
    }

    private var summaryToastMessage: String {
        summaryViewModel.isDeletingSummary
            ? "deleting_summary".localized
            : "updating_summary".localized
    }

    private var summaryToastBottomPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return UIApplication.bottomSafeAreaInset + 26
        } else {
            return UIApplication.bottomSafeAreaInset + 56
        }
    }

    private var shouldShowBottomBackdropBlur: Bool {
        true
    }

    init(opensOnSearch: Bool = false, initialTab: MainTab? = nil) {
        self.opensOnSearch = opensOnSearch

        let resolvedInitialTab = initialTab ?? .profile
        let initialInputExpanded: Bool
        if #available(iOS 26.0, *) {
            initialInputExpanded = opensOnSearch
        } else {
            initialInputExpanded = true
        }
        _selectedTab = State(initialValue: resolvedInitialTab)
        _isMessageInputExpanded = State(initialValue: initialInputExpanded)
        _modernSelection = State(
            initialValue: opensOnSearch ? .search : ModernTabSelection(tab: resolvedInitialTab)
        )
    }

    private var modernSelectionBinding: Binding<ModernTabSelection> {
        Binding(
            get: { modernSelection },
            set: { newValue in
                var transaction = Transaction()
                transaction.animation = nil
                withTransaction(transaction) {
                    modernSelection = newValue
                }
            }
        )
    }

    private var isChatTabActive: Bool {
        if #available(iOS 26.0, *) {
            return modernSelection == .search
        }

        let onSavedMessages = navigationManager.activeRoute == .savedMessages
            || navigationManager.isSavedMessagesPresentedFromChatList
        return isMessageInputExpanded && !onSavedMessages
    }

    private var chatAccountBottomOverlayBinding: Binding<Bool> {
        Binding(
            get: {
                navigationManager.showAccountView
                    && !chatViewModel.messagesData.isEmpty
                    && isChatTabActive
            },
            set: { isPresented in
                navigationManager.showAccountView = isPresented
            }
        )
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if #available(iOS 26.0, *) {
                modernTabContainer
            } else {
                legacyTabContainer
            }

            if isSummaryToastVisible {
                SummaryUpdatingToastView(
                    message: summaryToastMessage,
                    bottomPadding: summaryToastBottomPadding
                )
                .allowsHitTesting(false)
            }

            AccountBottomOverlayContainer(isPresented: chatAccountBottomOverlayBinding)
                .zIndex(1000)
        }
        .animation(.easeInOut(duration: 0.2), value: isSummaryToastVisible)
        .onAppear {
            previousTabBarHiddenAppearance = UITabBar.appearance().isHidden
            UITabBar.appearance().isHidden = true
            navigationManager.lastActiveMainTab = selectedTab
        }
        .onDisappear {
            if let previousTabBarHiddenAppearance {
                UITabBar.appearance().isHidden = previousTabBarHiddenAppearance
            } else {
                UITabBar.appearance().isHidden = false
            }
        }
        .task {
            applyUploadDeepLinkIfNeeded()
            await bootstrapChatSessionIfNeeded()
            registerDeviceTokenIfPossible()
        }
        .onChange(of: userViewModel.user?.id) { _, _ in
            registerDeviceTokenIfPossible()
            Task { await bootstrapChatSessionIfNeeded() }
        }
        .onChange(of: userViewModel.activeAccount?.id) { _, _ in
            registerDeviceTokenIfPossible()
        }
        .onChange(of: userViewModel.isProfileComplete) { _, isComplete in
            guard isComplete else { return }
            Task { await bootstrapChatSessionIfNeeded() }
        }
        .onChange(of: navigationManager.pendingUploadDeepLink) { _, _ in
            applyUploadDeepLinkIfNeeded()
        }
        .onChange(of: navigationManager.pendingChatDeepLink) { _, _ in
            Task { await bootstrapChatSessionIfNeeded() }
        }
        .onChange(of: chatViewModel.chats.count) { _, _ in
            Task { await bootstrapChatSessionIfNeeded() }
        }
    }

    private func applyUploadDeepLinkIfNeeded() {
        guard let link = navigationManager.pendingUploadDeepLink else { return }
        selectedTab = .records
        modernSelection = .records
        navigationManager.lastActiveMainTab = .records
        if link == .review {
            navigationManager.shouldOpenUploadsSheetOnRecordsTab = true
        }
        navigationManager.pendingUploadDeepLink = nil
    }

    /// Registers the device's FCM token with the backend for the current user on every
    /// launch into the main app, so push delivery works for returning (already-onboarded)
    /// users and after token rotation — not only during onboarding.
    private func registerDeviceTokenIfPossible() {
        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else {
            return
        }
        fcmTokenService.observeDeviceToken(pushManager: pushManager, userId: userId)
    }

    @MainActor
    private func bootstrapChatSessionIfNeeded() async {
        guard userViewModel.isProfileComplete else { return }
        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else { return }

        var didEstablishChat = false

        if let link = await navigationManager.resolvePendingChatDeepLink(
            chatViewModel: chatViewModel,
            userId: userId
        ),
           let chat = chatViewModel.chats.first(where: { $0.id == link.chatId }) {
            await presentChatFromNotification(link, chat: chat)
            didEstablishChat = true
        } else if navigationManager.pendingChatDeepLink == nil, chatViewModel.chat == nil {
            await chatViewModel.restoreLastActiveChat()
            didEstablishChat = chatViewModel.chat != nil
        }

        guard didEstablishChat else { return }
        await completeChatSessionBootstrap(userId: userId)
    }

    @MainActor
    private func completeChatSessionBootstrap(userId: String) async {
        if networkMonitor.isConnected {
            await chatViewModel.resumePendingAssistantReplyIfNeeded(userId: userId)
        }
        if let user = userViewModel.user {
            chatViewModel.addInitialMessagesIfFirstLaunch(userName: user.displayableName)
        }
    }

    @MainActor
    private func presentChatFromNotification(
        _ link: FollowUpNotificationDeepLink,
        chat: ChatData
    ) async {
        await chatViewModel.switchToChat(chat, skip: false, waitForMessages: true)

        if let subtitle = link.subtitle, !subtitle.isEmpty {
            await chatViewModel.appendFollowUpNotificationMessage(
                chatId: link.chatId,
                subtitle: subtitle,
                notificationId: link.notificationId
            )
        }

        summaryViewModel.isFetchingChatSummaries = false
        closeAccountOverlayIfNeeded()
        navigationManager.isChatListOverlayPresented = false
        navigationManager.opensChatRouteOnSearchTab = true
        navigationManager.navigate(to: .chat)
        presentChatTabForDeepLink()
    }

    private func presentChatTabForDeepLink() {
        if #available(iOS 26.0, *) {
            shouldSkipNextSearchChatCreation = true
            withAnimation(.smooth(duration: 0.25)) {
                isMessageInputExpanded = true
            }
            setModernSelectionWithoutAnimation(.search)
        } else {
            withAnimation(.smooth(duration: 0.25)) {
                isMessageInputExpanded = true
            }
        }
    }

    @available(iOS 26.0, *)
    private var modernTabContainer: some View {
        TabView(selection: modernSelectionBinding) {
            Tab(value: ModernTabSelection.search, role: .search) {
                ChatView(
                    isMessageInputExpanded: isMessageInputExpanded,
                    showsBottomInput: false,
                    trailingAccessoryIcon: selectedTab.icon, trailingAccessoryAction: {
                        var transaction = Transaction()
                        transaction.animation = nil
                        withTransaction(transaction) {
                            modernSelection = ModernTabSelection(tab: selectedTab)
                        }
                    }, externalShowOptions: $accessoryShowOptions
                )
                .toolbar(Visibility.hidden, for: .tabBar)
                .toolbarBackground(Visibility.hidden, for: .tabBar)
            } label: {
                dismissTabLabel
            }

            Tab(value: ModernTabSelection.profile) {
                UserProfile()
                    .toolbar(Visibility.hidden, for: .tabBar)
                    .toolbarBackground(Visibility.hidden, for: .tabBar)
            } label: {
                tabLabel(for: .profile)
            }
            
            Tab(value: ModernTabSelection.records) {
                MedicalRecordsView(
                    openMedecalRecordsView: .constant(true),
                    onExploreAIComplete: handleExploreAICompletion
                )
                .toolbar(Visibility.hidden, for: .tabBar)
                .toolbarBackground(Visibility.hidden, for: .tabBar)
            } label: {
                tabLabel(for: .records)
            }

            Tab(value: ModernTabSelection.summaries) {
                SoapNotesView()
                    .toolbar(Visibility.hidden, for: .tabBar)
                    .toolbarBackground(Visibility.hidden, for: .tabBar)
            } label: {
                tabLabel(for: .summaries)
            }

            Tab(value: ModernTabSelection.savedMessages) {
                SavedMessagesView(
                    openSavedMessages: Binding(
                        get: { navigationManager.activeRoute == .savedMessages },
                        set: { isOpen in
                            if !isOpen { navigationManager.navigate(to: .chat) }
                        }
                    ),
                    showOptions: $savedMessageShowOptions,
                    openSideBar: nil
                )
                .toolbar(Visibility.hidden, for: .tabBar)
                .toolbarBackground(Visibility.hidden, for: .tabBar)
            } label: {
                EmptyView()
            }
        }
        .animation(ChatMainSectionTransition.animation, value: modernSelection)
        .toolbar(.hidden, for: .tabBar)
        .toolbarBackground(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if #available(iOS 26.0, *) {
                if navigationManager.shouldShowCustomTabBar {
                    let onSavedMessages = modernSelection == .savedMessages
                        || navigationManager.isSavedMessagesPresentedFromChatList
                    let savedMessagesShowOptionsBinding = navigationManager.isSavedMessagesPresentedFromChatList
                        ? $navigationManager.chatListNotesShowOptions
                        : $savedMessageShowOptions
                    ZStack(alignment: .bottom) {
                        if shouldShowBottomBackdropBlur {
                            DirectionalBlurView(edge: .bottom)
                                .frame(height: blurBackdropHeight)
                                .offset(y: UIApplication.bottomSafeAreaInset)
                                .ignoresSafeArea(edges: .bottom)
                                .allowsHitTesting(false)
                        }

                        CustomTabBar(
                            activeTab: $selectedTab,
                            isMessageInputExpanded: $isMessageInputExpanded,
                            messageText: onSavedMessages ? $savedMessageText : $accessoryMessageText,
                            showOptions: onSavedMessages ? savedMessagesShowOptionsBinding : $accessoryShowOptions,
                            isFilePickerPresented: onSavedMessages ? $savedMessageIsFilePickerPresented : $accessoryIsFilePickerPresented,
                            showPhotoPicker: onSavedMessages ? $savedMessageShowPhotoPicker : $accessoryShowPhotoPicker,
                            selectedFiles: onSavedMessages ? $savedMessageSelectedFiles : $accessorySelectedFiles,
                            selectedImages: onSavedMessages ? $savedMessageSelectedImages : $accessorySelectedImages,
                            focusedField: onSavedMessages ? $savedMessageFocusedField : $accessoryFocusedField,
                            sendMessageAction: {
                                if onSavedMessages {
                                    saveSavedMessage()
                                } else {
                                    await sendAccessoryMessage()
                                }
                            },
                            isSavedMessagesInput: onSavedMessages,
                            inputPlaceholderText: onSavedMessages ? "Save note...".localized : nil,
                            showOptionsFileButton: true,
                            shouldTriggerSelectionForActiveTab: onSavedMessages,
                            onTabSelected: { tab in
                                isMessageInputExpanded = false
                                if modernSelection == .savedMessages {
                                    setModernSelectionWithoutAnimation(ModernTabSelection(tab: tab))
                                    navigationManager.navigate(to: .chat)
                                } else {
                                    switch tab {
                                    case .profile:
                                        modernSelection = .profile
                                    case .records:
                                        modernSelection = .records
                                    case .summaries:
                                        modernSelection = .summaries
                                    }
                                }
                            }
                        )
                        .padding(.bottom, isKeyboardVisible ? 0 : tabBarBottomPadding)
                        .glassCardShadow()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .transition(.offset(y: 24).combined(with: .opacity))
                }
            }
        }
        .animation(.smooth(duration: 0.28), value: navigationManager.shouldShowCustomTabBar)
        .onChange(of: navigationManager.isSavedMessagesPresentedFromChatList) { _, isPresented in
            if isPresented {
                isMessageInputExpanded = true
            } else if modernSelection != .savedMessages,
                      !navigationManager.isChatListOverlayPresented {
                isMessageInputExpanded = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
            isKeyboardVisible = !isKeyboardHiding(notification: notification)
        }
        .onChange(of: modernSelection) { _, newValue in
            closeAccountOverlayIfNeeded()
            navigationManager.triggerUserProfileEditReset()
            switch newValue {
            case .profile:
                selectedTab = .profile
                isMessageInputExpanded = false
                navigationManager.lastActiveMainTab = .profile
            case .records:
                selectedTab = .records
                isMessageInputExpanded = false
                navigationManager.lastActiveMainTab = .records
            case .summaries:
                selectedTab = .summaries
                isMessageInputExpanded = false
                navigationManager.lastActiveMainTab = .summaries
            case .savedMessages:
                navigationManager.navigate(to: .savedMessages)
                isMessageInputExpanded = true
            case .search:
                if shouldSkipNextSearchChatCreation {
                    shouldSkipNextSearchChatCreation = false
                } else {
                    dismiss()
                }
                break
            }
        }
        .onChange(of: navigationManager.activeRoute) { _, route in
            guard #available(iOS 26.0, *) else { return }
            applyAnimatedChatMainRouteChange(for: route)
        }
        .onChange(of: isMessageInputExpanded) { _, expanded in
            guard modernSelection != .savedMessages else { return }
            inputExpansionTransitionToken += 1
            let token = inputExpansionTransitionToken

            if expanded {
                shouldSkipNextSearchChatCreation = true
                if modernSelection != .search {
                    // Let tab bar expand animation complete before switching heavy TabView content.
                    DispatchQueue.main.asyncAfter(deadline: .now() + messageInputExpandAnimationDuration) {
                        guard token == inputExpansionTransitionToken,
                              isMessageInputExpanded,
                              modernSelection != .search else { return }
                        setModernSelectionWithoutAnimation(.search)
                    }
                }
            } else {
                if modernSelection == .search {
                    // Delay heavy tab swap slightly so collapse animation can complete smoothly.
                    DispatchQueue.main.asyncAfter(deadline: .now() + messageInputCollapseAnimationDuration) {
                        guard token == inputExpansionTransitionToken,
                              !isMessageInputExpanded,
                              modernSelection == .search else { return }
                        setModernSelectionWithoutAnimation(ModernTabSelection(tab: selectedTab))
                    }
                }
            }
        }
    }

    private func setModernSelectionWithoutAnimation(_ newValue: ModernTabSelection) {
        var transaction = Transaction()
        transaction.animation = nil
        withTransaction(transaction) {
            modernSelection = newValue
        }
    }

    @available(iOS 26.0, *)
    private func applyAnimatedChatMainRouteChange(for route: Route) {
        withAnimation(ChatMainSectionTransition.animation) {
            switch route {
            case .savedMessages:
                if modernSelection != .savedMessages {
                    modernSelection = .savedMessages
                }
            case .chat:
                if modernSelection == .savedMessages {
                    shouldSkipNextSearchChatCreation = true
                    modernSelection = .search
                    isMessageInputExpanded = true
                }
            default:
                break
            }
        }
    }

    private var legacyTabContainer: some View {
        let onSavedMessages = navigationManager.activeRoute == .savedMessages
            || navigationManager.isSavedMessagesPresentedFromChatList
        let savedMessagesShowOptionsBinding = navigationManager.isSavedMessagesPresentedFromChatList
            ? $navigationManager.chatListNotesShowOptions
            : $savedMessageShowOptions
        return VStack(spacing: 0) {
            Group {
                if onSavedMessages {
                    SavedMessagesView(
                        openSavedMessages: Binding(
                            get: { navigationManager.activeRoute == .savedMessages },
                            set: { isOpen in
                                if !isOpen { navigationManager.navigateToChatMainSection(.chat) }
                            }
                        ),
                        showOptions: $savedMessageShowOptions,
                        openSideBar: nil
                    )
                    .transition(.opacity)
                } else if isMessageInputExpanded {
                    ChatView(
                        isMessageInputExpanded: isMessageInputExpanded,
                        showsBottomInput: false,
                        trailingAccessoryIcon: selectedTab.icon, trailingAccessoryAction: {
                            isMessageInputExpanded = false
                        }, externalShowOptions: $accessoryShowOptions
                    )
                    .transition(.opacity)
                } else {
                    switch selectedTab {
                    case .profile:
                        UserProfile()
                    case .records:
                        MedicalRecordsView(
                            openMedecalRecordsView: .constant(true),
                            onExploreAIComplete: handleExploreAICompletion
                        )
                    case .summaries:
                        SoapNotesView()
                    }
                }
            }
            .animation(ChatMainSectionTransition.animation, value: navigationManager.activeRoute)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if navigationManager.shouldShowCustomTabBar {
                    ZStack(alignment: .bottom) {
                        if shouldShowBottomBackdropBlur {
                            DirectionalBlurView(edge: .bottom)
                                .frame(height: blurBackdropHeight)
                                .offset(y: UIApplication.bottomSafeAreaInset)
                                .ignoresSafeArea(edges: .bottom)
                                .allowsHitTesting(false)
                        }

                        if onSavedMessages || isMessageInputExpanded {
                            CustomTabBar(
                                activeTab: $selectedTab,
                                isMessageInputExpanded: $isMessageInputExpanded,
                                messageText: onSavedMessages ? $savedMessageText : $accessoryMessageText,
                                showOptions: onSavedMessages ? savedMessagesShowOptionsBinding : $accessoryShowOptions,
                                isFilePickerPresented: onSavedMessages ? $savedMessageIsFilePickerPresented : $accessoryIsFilePickerPresented,
                                showPhotoPicker: onSavedMessages ? $savedMessageShowPhotoPicker : $accessoryShowPhotoPicker,
                                selectedFiles: onSavedMessages ? $savedMessageSelectedFiles : $accessorySelectedFiles,
                                selectedImages: onSavedMessages ? $savedMessageSelectedImages : $accessorySelectedImages,
                                focusedField: onSavedMessages ? $savedMessageFocusedField : $accessoryFocusedField,
                                sendMessageAction: {
                                    if onSavedMessages {
                                        saveSavedMessage()
                                    } else {
                                        await sendAccessoryMessage()
                                    }
                                },
                                isSavedMessagesInput: onSavedMessages,
                                inputPlaceholderText: onSavedMessages ? "Save note...".localized : nil,
                                showOptionsFileButton: true,
                                shouldTriggerSelectionForActiveTab: onSavedMessages,
                                onTabSelected: { tab in
                                    closeAccountOverlayIfNeeded()
                                    navigationManager.triggerUserProfileEditReset()
                                    if onSavedMessages {
                                        navigationManager.opensChatRouteOnSearchTab = false
                                        selectedTab = tab
                                        navigationManager.navigate(to: .chat)
                                    } else {
                                        selectedTab = tab
                                    }
                                }
                            )
                            .padding(.bottom, isKeyboardVisible ? 0 : tabBarBottomPadding)
                            .glassCardShadow()
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        } else {
                            MainTabBarView(
                                selectedTab: $selectedTab,
                                onAnyTabTap: {
                                    closeAccountOverlayIfNeeded()
                                    navigationManager.triggerUserProfileEditReset()
                                },
                                onTrailingButtonTap: {
                                    closeAccountOverlayIfNeeded()
                                    navigationManager.triggerUserProfileEditReset()
                                    withAnimation(.smooth(duration: 0.25)) {
                                        isMessageInputExpanded = true
                                    }
                                }
                            )
                            .padding(.horizontal, 16)
                            .padding(.bottom, tabBarBottomPadding)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .transition(.offset(y: 24).combined(with: .opacity))
                }
            }
        }
    }

    private func handleExploreAICompletion() {
        if #available(iOS 26.0, *) {
            shouldSkipNextSearchChatCreation = true
            withAnimation(.smooth(duration: 0.25)) {
                isMessageInputExpanded = true
            }
            setModernSelectionWithoutAnimation(.search)
        } else {
            withAnimation(.smooth(duration: 0.25)) {
                isMessageInputExpanded = true
            }
        }
    }

    private func closeAccountOverlayIfNeeded() {
        if navigationManager.showAccountView {
            navigationManager.showAccountView = false
        }
    }

    @MainActor
    private func sendAccessoryMessage() async {
        guard let chatId = chatViewModel.chat?.id,
              let userId = userViewModel.user?.id else {
            return
        }

        let selectedMedicalIds = medicalRecordsViewModel.selectedMedicalRecordIds
        medicalRecordsViewModel.selectedMedicalRecordIds.removeAll()

        let localDocumentURLs = accessorySelectedFiles
        accessorySelectedFiles.removeAll()
        accessorySelectedImages.removeAll()

        let currentMessageText = accessoryMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
        accessoryMessageText = ""

        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let uploadedStorageKeys = fileUploadViewModel.uploadedStorageKeys
        let uploadedSignedFileUrls = fileUploadViewModel.uploadedSignedFileUrl.map { $0.absoluteString }
        let uploadedMetadataByPath = fileUploadViewModel.uploadedMetadataByPath
        let attachedFiles = makeAttachedFileReferences(
            uploadedFileUrls: uploadedFileUrls,
            uploadedStorageKeys: uploadedStorageKeys,
            uploadedSignedFileUrls: uploadedSignedFileUrls,
            uploadedMetadataByPath: uploadedMetadataByPath
        )
        let messageToSend: String? = currentMessageText.isEmpty ? nil : currentMessageText

        guard messageToSend != nil || !uploadedStorageKeys.isEmpty || !selectedMedicalIds.isEmpty else {
            return
        }

        let filesToSend: [CustomDataFilesType]? = uploadedStorageKeys.isEmpty
            ? nil
            : uploadedStorageKeys.map(makeChatAttachment)
        let originalId = UUID().uuidString
        let currentDate = Date()
        summaryViewModel.hideSummaryPopups()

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

        if !uploadedStorageKeys.isEmpty {
            fileListViewModel.appendUploadedFiles(
                urls: uploadedStorageKeys,
                userId: userId,
                chatId: chatId,
                createdAt: currentDate,
                uploadedMetadataByPath: uploadedMetadataByPath
            )
        }
        await chatViewModel.persistMessagesToLocal([localMessage])
        let messageToSendToBackend = localMessage.toChatMessage()
        let chatIdForLogging = chatId
        let messageIdForLogging = localMessage.id
        Task {
            let success = await chatViewModel.saveMessageToDatabase(messageToSendToBackend)
            if !success {
                Crashlytics.crashlytics().log(
                    "User message backend save failed; chatId=\(chatIdForLogging), messageId=\(messageIdForLogging)"
                )
            }
        }

        await chatViewModel.sendMessageStream(
            chatId: chatId,
            message: currentMessageText,
            userId: userId,
            files: uploadedStorageKeys.isEmpty ? nil : uploadedStorageKeys,
            attachedFiles: attachedFiles,
            localDocumentURLs: localDocumentURLs,
            medicalRecords: selectedMedicalIds,
            originalId: originalId
        )
        fileUploadViewModel.clearUploadedState()
    }

    private func saveSavedMessage() {
        let trimmedText = savedMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let uploadedStorageKeys = fileUploadViewModel.uploadedStorageKeys
        let filesToSend: [customFilesType]? = uploadedStorageKeys.isEmpty
            ? nil
            : uploadedStorageKeys.map { customFilesType(link: $0) }
        let stagedDocumentURLs = savedMessageSelectedFiles

        defer {
            ChatAIDocumentStaging.removeStagingCopies(at: stagedDocumentURLs)
            fileUploadViewModel.uploadedFileUrl.removeAll()
            fileUploadViewModel.uploadedStorageKeys.removeAll()
            savedMessageText = ""
            savedMessageSelectedFiles.removeAll()
            savedMessageSelectedImages.removeAll()
        }

        guard !trimmedText.isEmpty || !(filesToSend ?? []).isEmpty else { return }

        let currentDate = Date()
        let tempNote = Note(
            id: UUID().uuidString,
            userId: userViewModel.user?.id ?? "",
            content: trimmedText.isEmpty ? nil : trimmedText,
            files: filesToSend,
            createdAt: Temporal.DateTime(currentDate)
        )
        chatViewModel.savedItems.append(.note(tempNote))
        chatViewModel.lastSavedNoteId = tempNote.id

        Task {
            guard let userID = userViewModel.user?.id else { return }
            await chatViewModel.addSavedMessage(message: tempNote, userID: userID)
            chatViewModel.lastSavedNoteId = nil
        }
    }

    private func makeChatAttachment(from storageKey: String) -> CustomDataFilesType {
        let fileName = S3StorageFileReference.fileName(from: storageKey)

        return CustomDataFilesType(
            link: storageKey,
            name: fileName,
            type: FileTypeResolver.mimeType(from: storageKey),
            kind: FileTypeResolver.fileKind(from: storageKey)
        )
    }

    private func makeAttachedFileReferences(
        uploadedFileUrls: [String],
        uploadedStorageKeys: [String],
        uploadedSignedFileUrls: [String],
        uploadedMetadataByPath: [String: UploadedFileMetadata]
    ) -> [AIAttachedFileReference] {
        uploadedFileUrls.enumerated().map { index, displayURL in
            let storageKey = index < uploadedStorageKeys.count
                ? uploadedStorageKeys[index]
                : (S3StorageFileReference.storageKey(from: displayURL) ?? displayURL)
            let accessURL = index < uploadedSignedFileUrls.count ? uploadedSignedFileUrls[index] : displayURL
            let metadata = uploadedMetadataByPath[storageKey]
            let fallbackName = S3StorageFileReference.fileName(from: storageKey)

            return AIAttachedFileReference(
                persistentPath: storageKey,
                accessURL: accessURL,
                name: metadata?.name ?? fallbackName,
                fileSize: metadata?.fileSize
            )
        }
    }

    @ViewBuilder
    private func tabLabel(for tab: MainTab) -> some View {
        Label {
            Text(tab.title)
        } icon: {
            Image(tab.icon)
                .renderingMode(.template)
        }
    }

    @ViewBuilder
    private var dismissTabLabel: some View {
        Image(.sideBarChat)
            .renderingMode(.original)
    }
}

private func isKeyboardHiding(notification: Notification) -> Bool {
    guard let userInfo = notification.userInfo,
          let frameValue = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
        return false
    }

    let keyboardFrame = frameValue.cgRectValue
    return keyboardFrame.origin.y >= UIScreen.main.bounds.height
}

private enum ModernTabSelection: Hashable {
    case search
    case savedMessages
    case profile
    case records
    case summaries

    init(tab: MainTab) {
        switch tab {
        case .profile:
            self = .profile
        case .records:
            self = .records
        case .summaries:
            self = .summaries
        }
    }
}

#Preview {
    @Previewable @State var selectedTab: MainTab = .profile
    MainTabBarView(selectedTab: $selectedTab, onAnyTabTap: {}, onTrailingButtonTap: {})
}


struct MainTabBarView: View {
    @Binding var selectedTab: MainTab
    var onAnyTabTap: () -> Void
    var onTrailingButtonTap: () -> Void
    
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(MainTab.allCases, id: \.self) { tab in
                    tabItem(tab)
                }
            }
            .glassCardStyle(cornerRadius: 32, shadow: .bottom)
            .frame(maxWidth: .infinity)
            
            UniversalCircleButton(action: onTrailingButtonTap, size: 64, cornerRadius: 32) {
                Image(.sideBarChat)
                    .font(.system(size: 16, weight: .semibold))
            }
            .clipShape(Circle())
        }
        .padding(.horizontal, 16)
    }
    
    @ViewBuilder
    private func tabItem(_ tab: MainTab) -> some View {
        let isSelected = selectedTab == tab
        
        Button {
            onAnyTabTap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 6) {
                Image(tab.icon)
                    .renderingMode(.template)
                    .foregroundStyle(isSelected ? tab.accentColor : Color.black)
                
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? tab.accentColor : Color.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 32)
                        .fill(Color.black.opacity(0.06))
                        .padding(2)
                        .matchedGeometryEffect(id: "TAB_BACKGROUND", in: animation)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
