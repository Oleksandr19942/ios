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
    @EnvironmentObject var navigationManager: NavigationManager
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
    @State private var isChatListPresented = false
    @State private var isMessageInputExpanded = true
    @Namespace private var accountOverlayNamespace
    private let tabBarBottomPadding: CGFloat = -8

    private var blurBackdropHeight: CGFloat {
        UIApplication.bottomSafeAreaInset + 96
    }

    private var activeTabBinding: Binding<MainTab> {
        Binding(
            get: { navigationManager.lastActiveMainTab },
            set: { navigationManager.lastActiveMainTab = $0 }
        )
    }
    
    @FocusState private var focusedField: ChatFocusField?

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                if isSearchActive {
                    SearchBarView(
                        searchText: $searchText,
                        isSearching: $isSearching,
                        isSearchActive: $isSearchActive,
                        cornerRadius: 25
                    )
                    .focused($focusedField, equals: .savedMessages)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            focusedField = .savedMessages
                        }
                    }
                }

                ChatInterface(
                    chatViewModel: chatViewModel,
                    searchText: $searchText,
                    isSearchActive: $isSearchActive,
                    showOptions: $showOptions,
                    selectedMainTab: .notes,
                    onSelectMainTab: switchMainSection,
                    onLeadingHeaderButtonTap: {
                        if let openSideBar {
                            openSideBar()
                        } else {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
                                isChatListPresented = true
                            }
                        }
                    },
                    onTrailingHeaderButtonTap: {
                        withAnimation(.spring()) {
                            navigationManager.showAccountView = true
                        }
                    },
                    onCreateChatButtonTap: {
                        Task {
                            await createNewChatFromNotes()
                        }
                    },
                    accountOverlayNamespace: accountOverlayNamespace,
                    accountOverlayHeroID: "accountOverlayHero",
                    isSavedMessages: true
                )
                .transition(.opacity)
                .defaultScrollAnchor(.bottomLeading)
                .animation(.easeInOut, value: chatViewModel.savedItems.isEmpty)
            }

            if #available(iOS 26.0, *) {
                if navigationManager.shouldShowCustomTabBar {
                    ZStack(alignment: .bottom) {
                        DirectionalBlurView(edge: .bottom)
                            .frame(height: blurBackdropHeight)
                            .offset(y: UIApplication.bottomSafeAreaInset)
                            .ignoresSafeArea(edges: .bottom)
                            .allowsHitTesting(false)

                        CustomTabBar(
                            activeTab: activeTabBinding,
                            isMessageInputExpanded: $isMessageInputExpanded,
                            messageText: $messageText,
                            showOptions: $showOptions,
                            isFilePickerPresented: $isFilePickerPresented,
                            showPhotoPicker: $showPhotoPicker,
                            selectedFiles: $selectedDocumentURLs,
                            selectedImages: $selectedImages,
                            focusedField: $focusedField,
                            sendMessageAction: {
                                saveMessage()
                            },
                            isSavedMessagesInput: true,
                            inputPlaceholderText: "Save note...".localized,
                            showOptionsFileButton: true,
                            shouldTriggerSelectionForActiveTab: true,
                            onTabSelected: { tab in
                                navigationManager.opensChatRouteOnSearchTab = false
                                navigationManager.lastActiveMainTab = tab
                                navigationManager.navigate(to: .chat)
                            }
                        )
                        .padding(.bottom, tabBarBottomPadding)
                    }
                    .zIndex(5)
                }
            }

            if isChatListPresented {
                ChatListView(
                    selectedItem: .savedMessages,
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
        .task(id: searchText) {
            try? await Task.sleep(nanoseconds: 500 * 1_000_000)
            guard !Task.isCancelled, let userId = userViewModel.user?.id else { return }
            await noteViewModel.searchNotes(query: searchText.isEmpty ? nil : searchText, userId: userId, limit: nil)
        }
    }

    @MainActor
    private func switchMainSection(to tab: ChatMainTab) {
        guard tab == .chat else { return }

        chatViewModel.skipNextRefreshChatData = true
        navigationManager.opensChatRouteOnSearchTab = true
        isSearchActive = false
        searchText = ""
        showOptions = false
        focusedField = nil
        hideKeyboard()
        navigationManager.navigate(to: .chat)
    }

    @MainActor
    private func createNewChatFromNotes() async {
        isSearchActive = false
        searchText = ""
        showOptions = false
        focusedField = nil
        hideKeyboard()

        guard let userId = userViewModel.user?.id ?? userViewModel.activeAccount?.id else { return }
        chatViewModel.skipNextRefreshChatData = true
        navigationManager.opensChatRouteOnSearchTab = true
        navigationManager.navigate(to: .chat)
        await chatViewModel.createAndSetupChat(for: userId)
    }

    private func saveMessage() {
        let trimmedText = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasLocalAttachments = !selectedDocumentURLs.isEmpty || !selectedImages.isEmpty
        guard !trimmedText.isEmpty || hasLocalAttachments else { return }

        let uploadedFileUrls = fileUploadViewModel.uploadedFileUrl.map { $0.absoluteString }
        let filesToSend: [customFilesType]? = hasLocalAttachments
            ? uploadedFileUrls.map { customFilesType(link: $0) }
            : nil

        guard !trimmedText.isEmpty || !(filesToSend ?? []).isEmpty else { return }

        let currentDate = Date()
        fileUploadViewModel.uploadedFileUrl.removeAll()
        messageText = ""
        selectedDocumentURLs.removeAll()
        selectedImages.removeAll()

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
}

#Preview {
    SavedMessagesView(openSavedMessages: .constant(true))
}
