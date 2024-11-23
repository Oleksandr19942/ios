//
//  ContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 01.06.2024.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @Environment(NetworkMonitor.self) private var networkMonitor
    
    @State private var isUserProfileComplete: Bool = false
    @State private var isLoading: Bool = true
    
    var body: some View {
        ZStack {
            Group {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(2)
                        .padding(20)
                        .background(Color.white.opacity(0.7))
                        .cornerRadius(10)
                } else {
                    if isUserProfileComplete {
                        ChatView()
                    } else {
                        LoginView()
                    }
                }
            }
            .onAppear {
                Task {
                    await loadUserProfile()
                }
            }
            .onAppear {
                Task {
                    if let user = userViewModel.user {
                        await chatViewModel.getChatByUserID(user.id)
                    } else {
                        print("User data is not available")
                    }
                    
                    await chatViewModel.fetchMessagesForChat(chatId: chatViewModel.chat?.id ?? "")
                }
                chatViewModel.addInitialMessagesIfFirstLaunch(userName: userViewModel.user?.displayName ?? "")
            }
            .overlay {
                if !networkMonitor.isConnected {
                    NetworkErrorLabel()
                }
            }
        }
    }
    
    private func loadUserProfile() async {
        await userViewModel.profile()
        checkUserProfile()
    }
    
    private func checkUserProfile() {
        if userViewModel.user != nil {
            isUserProfileComplete = true
        } else {
            isUserProfileComplete = false
        }
        isLoading = false
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().modelContainer(PreviewModelContainer.shared)
    }
}
