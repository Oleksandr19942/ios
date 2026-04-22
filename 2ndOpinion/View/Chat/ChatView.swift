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
    
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(NetworkMonitor.self) private var networkMonitor

    // MARK: - State Properties
    @State private var searchText = ""
    @State private var isSearchActive = false
    @State private var showOptions = false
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
                    showOptions: $showOptions,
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
                    isSavedMessages: false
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
    private func switchMainSection(to tab: ChatMainTab) {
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
}

// MARK: - Preview

#Preview {
    ChatView()
}
