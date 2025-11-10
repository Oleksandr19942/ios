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
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isSearchFocused = true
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
        }
        .padding(.top, UIApplication.topSafeAreaInset)
        .padding(.trailing, 16)
    }
}
