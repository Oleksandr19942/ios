//
//  ChatSearchHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.10.2025.
//

import SwiftUI

struct ChatSearchHeaderView: View {
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @FocusState private var isSearchFocused: Bool
    
    var onNewChat: (() -> Void)?

    var body: some View {
        HStack {
            SearchBarView(
                searchText: $chatViewModel.searchText,
                isSearching: $chatViewModel.isSearching,
                isSearchActive: $chatViewModel.isSearchActive,
                showCancelButton: chatViewModel.expandSideBarToFullWidth,
                backgroundColor: Color.grey,
                placeholderText: "search.placeholder".localized,
                cornerRadius: 16,
                includeHorizontalPadding: false,
                onCancel: {
                    withAnimation {
                        chatViewModel.expandSideBarToFullWidth = false
                    }
                    isSearchFocused = false
                }
            )
            .focused($isSearchFocused)
            .onChange(of: isSearchFocused) { focused in
                withAnimation {
                    chatViewModel.expandSideBarToFullWidth = chatViewModel.forceFullWidthSidebar || focused
                }
            }
            .onChange(of: chatViewModel.searchText) {
                Task {
                    if let userId = userViewModel.user?.id {
                        try? await chatViewModel.searchChats(
                            query: chatViewModel.searchText.isEmpty ? nil : chatViewModel.searchText,
                            userId: userId
                        )
                    }
                }
            }

            if !chatViewModel.expandSideBarToFullWidth {
                Button {
                    Task { @MainActor in
                        guard let createdUserID = userViewModel.activeAccount?.id else { return }
                        if !chatViewModel.messagesData.isEmpty {
                            await chatViewModel.createAndSetupChat(
                                for: createdUserID
                            )
                        } else {
                            await chatViewModel.createAndSetupChat(
                                for: createdUserID,
                                onlyIfMessagesExist: true
                            )
                        }

                        onNewChat?()
                    }
                } label: {
                    Image(.newChat)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.top, topPadding)
        .padding(.trailing, 16)
    }
    
    private var topPadding: CGFloat {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows
            .first

        let safeAreaTop = window?.safeAreaInsets.top ?? 0
        return 0 + safeAreaTop
    }
}
