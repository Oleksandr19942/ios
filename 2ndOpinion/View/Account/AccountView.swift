//
//  AccountView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 06.11.2025.
//

import SwiftUI

struct AccountView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var summeryViewModel: SummeryViewModel
    @EnvironmentObject var fileListViewModel: FileListViewModel
    
    @State private var showSubscriptionSheet = false
    
    private var addChildAction: AddChildAction {
        userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            UniversalHeaderView(
                leftImage: "closeAccount",
                rightImage: "accountSettings",
                title: "Account".localized,
                useCircleLeftButton: true,
                usePlainRightButton: true,
                onLeftTap: {
                    withAnimation(.spring()) {
                        isPresented = false
                    }
                },
                onRightTap: {
                    DispatchQueue.main.async {
                        navigationManager.showSettingsView = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        withAnimation(.spring()) {
                            isPresented = false
                        }
                    }
                }
            )
            .padding(.horizontal, 8)

            VStack(spacing: 16) {
                ForEach(userViewModel.sortedAssociatedAccounts, id: \.id) { user in
                    Button(action: {
                        Task {
                            await MainActor.run {
                                chatViewModel.clearChatData()
                                chatViewModel.stopListening()
                                summeryViewModel.stopListening()
                                isPresented = false
                                userViewModel.stopUserSubscription()
                                userViewModel.clearUserActiveUser()
                                medicalRecordsViewModel.clearRecords()
                                summeryViewModel.allSummaries.removeAll()
                                summeryViewModel.isFetchingChatSummaries = false
                                fileListViewModel.files.removeAll()
                                UserDefaults.standard.lastActiveChatId = nil
                            }
                            userViewModel.switchAccount(selectedAccount: user)

                            if let userID = userViewModel.activeAccount?.id {
                                await userViewModel.fetchUserByID(userID)

                                let savedItems = await chatViewModel.fetchSavedMessages(userID: userID)
                                await MainActor.run {
                                    chatViewModel.savedItems = savedItems
                                }
                            }
                        }
                    }) {
                        UserProfileItemView(user: user, userViewModel: userViewModel)
                    }
                    .disabled(user.id == userViewModel.activeAccount?.id)
                }
            }
            .padding(.top, 8)

            Spacer()

            Button(action: {
                switch addChildAction {
                case .showChildProfile:
                    DispatchQueue.main.async {
                        navigationManager.showChildProfile = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        withAnimation(.spring()) {
                            isPresented = false
                        }
                    }
                case .showSubscriptionSheet:
                    showSubscriptionSheet = true
                case .disableButton:
                    break
                }
            }) {
                HStack(spacing: 12) {
                    Image(.addChild)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 14)
                    .opacity(userViewModel.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel) ? 1 : 0.3)
                    
                    Text("Add profile".localized)
                        .foregroundColor(userViewModel.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel) ? .black : .gray)
                        .lineLimit(1)
                        .customFont(style: .bodyLMediumTight)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Color.black.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 22))
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
            .disabled(addChildAction == .disableButton)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    hideKeyboard()
                }
            }
        }
        .padding(.top, 8)
        .frame(height: 180 + CGFloat(max(userViewModel.sortedAssociatedAccounts.count - 1, 0)) * 40)
        .cornerRadius(32)
        .glassCardStyle(cornerRadius: 32, shadow: .top)
        .padding(.horizontal)
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
        }
    }
}
