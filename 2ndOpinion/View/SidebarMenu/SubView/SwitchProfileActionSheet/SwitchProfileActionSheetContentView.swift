//
//  SwitchProfileActionSheetContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct SwitchProfileActionSheetContentView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @State private var showChildProfile = false
    @State private var showChatScreen = false
    
    var dynamicHeight: CGFloat {
        let itemHeight: CGFloat = 60
        let addChildHeight: CGFloat = 40
        let headerHeight: CGFloat = 50
        let padding: CGFloat = 40
        let count = userViewModel.associatedAccounts.count
        return CGFloat(count) * itemHeight + addChildHeight + headerHeight + padding
    }
    
    
    var body: some View {
        VStack {
            Text("Accounts Center")
                .customFont(style: TypographyStyle.bodyLMedium)
            
            ScrollView {
                ForEach(Array(userViewModel.associatedAccounts.enumerated()), id: \.element.id) { index, user in
                    Button(action: {
                        Task {
                            userViewModel.switchAccount(selectedAccount: user)
                            if let userID = userViewModel.activeAccount?.id {
                                try await userViewModel.fetchUserByID(userID)
                                await MainActor.run {
                                    showChatScreen = true
                                }
                            }
                        }
                        chatViewModel.clearChatData()
                    }) {
                        if userViewModel.isLoading {
                            CustomProgressView()
                        } else {
                            UserProfileItemView(user: user, userViewModel: userViewModel)
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                        }
                    }
                    .buttonStyle(.plain)
                    if index < userViewModel.associatedAccounts.count - 1 {
                        Divider()
                        
                    }
                }
                Divider()
                Button(action: {
                    showChildProfile = true
                }) {
                    HStack(spacing: 8) {
                        Image(.addChild)
                            .resizable()
                            .frame(width: 36, height: 36)
                        
                        Text("Add Child Account")
                            .foregroundColor(Color.black)
                            .customFont(style: TypographyStyle.bodyLRegular)
                        Spacer()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
            )
        }
        .onAppear {
            Task {
                await userViewModel.fetchAssociatedAccounts()
            }
        }
        .padding()
        .presentationDetents([.height(dynamicHeight)])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showChildProfile) {
            ChildProfile()
        }
        .fullScreenCover(isPresented: $showChatScreen) {
            ChatView()
        }
    }
}
