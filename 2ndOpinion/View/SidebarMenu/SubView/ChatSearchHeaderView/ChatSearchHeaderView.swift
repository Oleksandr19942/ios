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
            .onChange(of: isSearchFocused) {
                withAnimation {
                    chatViewModel.expandSideBarToFullWidth = isSearchFocused
                }
            }
            .onChange(of: chatViewModel.searchText) {
                Task {
                    try? await chatViewModel.searchChats(
                        query: chatViewModel.searchText.isEmpty ? nil : chatViewModel.searchText
                    )
                }
            }

            if !chatViewModel.expandSideBarToFullWidth {
                Button {
                    Task {
                        guard let createdUserID = userViewModel.activeAccount?.id else {
                            return
                        }
                        let currentCount = chatViewModel.allChats.count
                        let newTopic = "Chat \(currentCount + 1)"
                        await chatViewModel.createAndSetupChat(
                            for: createdUserID,
                            userName: userViewModel.user?.displayableName,
                            topic: newTopic
                        )
                    }
                } label: {
                    Image(.newChat)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.top, 45)
    }
}
