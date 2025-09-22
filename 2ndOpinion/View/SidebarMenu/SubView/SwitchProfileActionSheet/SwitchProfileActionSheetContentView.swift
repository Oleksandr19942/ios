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
        let count = userViewModel.sortedAssociatedAccounts.count
        return CGFloat(count) * itemHeight + addChildHeight + headerHeight + padding
    }
    
    private var canAddMoreChildren: Bool {
        userViewModel.sortedAssociatedAccounts.count < 6
    }
    
    var body: some View {
        VStack {
            Text("AccountsCenter".localized)
                .customFont(style: TypographyStyle.bodyLMedium)
                .padding(.vertical, 8)
            
            ZStack {
                if userViewModel.isLoading {
                    VStack {
                        Spacer()
                        CustomProgressView()
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        ForEach(userViewModel.sortedAssociatedAccounts, id: \.id) { user in
                            Button(action: {
                                Task {
                                    userViewModel.switchAccount(selectedAccount: user)
                                    if let userID = userViewModel.activeAccount?.id {
                                        await userViewModel.fetchUserByID(userID)
                                        await MainActor.run {
                                            showChatScreen = true
                                        }
                                    }
                                }
                                chatViewModel.clearChatData()
                            }) {
                                UserProfileItemView(user: user, userViewModel: userViewModel)
                            }

                            if user.id != userViewModel.sortedAssociatedAccounts.last?.id {
                                Divider()
                            }
                        }

                        Divider()

                        Button(action: {
                            showChildProfile = true
                        }) {
                            HStack(spacing: 16) {
                                Image(.addChild)
                                    .resizable()
                                    .frame(width: 36, height: 36)
                                    .opacity(canAddMoreChildren ? 1 : 0.3)

                                Text(canAddMoreChildren ? "AddChildAccount".localized : "MaxChildrenLimit".localized)
                                    .foregroundColor(canAddMoreChildren ? .black : .gray)
                                    .customFont(style: TypographyStyle.bodyLRegular)
                                Spacer()
                            }
                        }
                        .frame(height: 40)
                        .padding(.horizontal)
                        .disabled(!canAddMoreChildren)
                    }
                }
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

//#Preview {
//    @MainActor
//    func makePreview() -> some View {
//        let mockRepository = MockUserRepository()
//        let chatViewModel = ChatViewModel()
//        let userViewModel = UserViewModel(userRepository: mockRepository, chatViewModel: chatViewModel)
//        userViewModel.associatedAccounts = [
//            User(id: "1", displayName: "Alice Test"),
//            User(id: "2", displayName: "Bob Test")
//        ]
//        userViewModel.isLoading = false
//        userViewModel.isProfileComplete = true
//        userViewModel.user = UserDataModel(id: "1", displayName: "Alice Test")
//        
//        return SwitchProfileActionSheetContentView()
//            .environmentObject(userViewModel)
//            .environmentObject(chatViewModel)
//    }
//
//    return makePreview()
//}
