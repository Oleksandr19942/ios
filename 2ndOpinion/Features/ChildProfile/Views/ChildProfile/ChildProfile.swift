//
//  ChildProfile.swift
//  2ndOpinion
//
//  Created by MacBook Pro 13 on 02.12.2024.
//

import SwiftUI

struct ChildProfile: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @EnvironmentObject private var chatViewModel: ChatViewModel
    @EnvironmentObject private var languageManager: LanguageService
    @EnvironmentObject private var navigationManager: NavigationService
    @EnvironmentObject private var summaryViewModel: SummaryViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ChildProfileScreen(
                viewModel: ChildProfileViewModel(
                    userViewModel: userViewModel,
                    chatViewModel: chatViewModel,
                    languageManager: languageManager,
                    navigationManager: navigationManager,
                    summaryViewModel: summaryViewModel
                ),
                isNetworkConnected: networkMonitor.isConnected,
                onCancel: { dismiss() }
            )
        }
        .fullScreenCover(isPresented: $userViewModel.showChatScreen) {
            ChatView()
        }
    }
}
