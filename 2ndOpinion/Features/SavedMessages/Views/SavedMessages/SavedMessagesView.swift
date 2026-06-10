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
    @EnvironmentObject var navigationManager: NavigationService
    @Binding var openSavedMessages: Bool
    @Binding var showOptions: Bool
    var openSideBar: (() -> Void)?
    var managesChatListOverlayState: Bool = true

    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isSearchActive = false
    @State private var isChatListPresented = false
    @Namespace private var accountOverlayNamespace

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
                    isChatListPresented: isChatListPresented,
                    onLeadingHeaderButtonTap: {
                        hideKeyboard()
                        showOptions = false
                        focusedField = nil
                        if !managesChatListOverlayState {
                            openSideBar?()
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
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !managesChatListOverlayState,
                   navigationManager.isSavedMessagesPresentedFromChatList {
                    Color.clear
                        .frame(height: UIApplication.customTabBarHeight + UIApplication.customTabBarBottomPadding)
                }
            }

            if isChatListPresented {
                ChatList(
                    selectedItem: .savedMessages,
                    onLeadingHeaderButtonTap: {},
                    onTrailingHeaderButtonTap: {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
                            isChatListPresented = false
                        }
                    },
                    onCreateChatButtonTap: {
                        Task {
                            await createNewChatFromNotes()
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.9)) {
                                isChatListPresented = false
                            }
                        }
                    },
                    shouldDismissOnChatSelection: true
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .transition(.move(edge: .leading))
                .zIndex(10)
            }
        }
        .onChange(of: isChatListPresented) { _, isPresented in
            guard managesChatListOverlayState else { return }
            if isPresented {
                navigationManager.isChatListOverlayPresented = true
            } else {
                navigationManager.resetChatListOverlayState()
            }
        }
        .onDisappear {
            guard managesChatListOverlayState else { return }
            navigationManager.resetChatListOverlayState()
        }
        .task(id: searchText) {
            try? await Task.sleep(nanoseconds: 500 * 1_000_000)
            guard !Task.isCancelled, let userId = userViewModel.user?.id else { return }
            await noteViewModel.searchNotes(query: searchText.isEmpty ? nil : searchText, userId: userId, limit: nil)
        }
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

}

#Preview {
    SavedMessagesView(
        openSavedMessages: .constant(true),
        showOptions: .constant(false)
    )
}
