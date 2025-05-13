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
    
    var body: some View {
        VStack {
            Text(userViewModel.associatedAccounts.count <= 1 ? "Add Child" : "Switch Account")
                .customFont(style: TypographyStyle.bodyLRegular)
            
            if userViewModel.isLoading {
                CustomProgressView()
            } else {
                ScrollView {
                    ForEach(userViewModel.associatedAccounts) { user in
                        Button(action: {
                            //                            Task {
                            //                                userViewModel.switchAccount(selectedAccount: user)
                            //                                if let userID = userViewModel.activeAccount?.id {
                            //                                    try await userViewModel.fetchUserByID(userID)
                            //                                    await MainActor.run {
                            //                                        showChatScreen = true
                            //                                    }
                            //                                }
                            //                            }
                            chatViewModel.clearChatData()
                        }) {
                            UserProfileItemView(user: user, userViewModel: userViewModel)
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color(hex: "#F2F2F2"), lineWidth: 1)
                                )
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            Spacer()
            Button(action: {
                showChildProfile = true
            }) {
                Text(userViewModel.associatedAccounts.count <= 1 ? "Add Child Account" : "Create New Account")
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("blue43"))
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .onAppear {
            Task {
                await userViewModel.fetchAssociatedAccounts()
            }
        }
        .padding()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showChildProfile) {
            ChildProfile()
        }
        .fullScreenCover(isPresented: $showChatScreen) {
            ChatView()
        }
    }
}
