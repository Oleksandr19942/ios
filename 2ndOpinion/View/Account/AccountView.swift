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
    @StateObject var healthKitManager = HealthKitManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showSubscriptionSheet = false
    @State private var openLogIn = false
    @State private var showLogOutModal = false
    
    private var addChildAction: AddChildAction {
        userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            UniversalHeaderView(leftImage: "close_profile", title: "Account".localized, onLeftTap: {
                withAnimation(.spring()) {
                    isPresented = false
                }
            })
            Text("PROFILES".localized)
                .customFont(style: .bodyMMedium)
                .padding(.leading, 16)
            
            
            ForEach(userViewModel.sortedAssociatedAccounts, id: \.id) { user in
                Button(action: {
                    Task {
                        await MainActor.run {
                            chatViewModel.clearChatData()
                            chatViewModel.stopListening()
                            isPresented = false
                            userViewModel.stopUserSubscription()
                            userViewModel.clearUserActiveUser()
                            medicalRecordsViewModel.clearRecords()
                            summeryViewModel.allSummaries.removeAll()
                            fileListViewModel.files.removeAll()
                            UserDefaults.standard.lastActiveChatId = nil
                        }
                        userViewModel.switchAccount(selectedAccount: user)
                        
                        await MainActor.run {
                            userViewModel.showUserSelector = false
                        }
                        if let userID = userViewModel.activeAccount?.id {
                            await userViewModel.fetchUserByID(userID)
                            
                            let savedItems = await chatViewModel.fetchSavedMessages(userID: userID)
                            await MainActor.run {
                                chatViewModel.savedItems = savedItems
                                chatViewModel.bookmarkedMessagesData = savedItems.compactMap {
                                    if case let .message(msg) = $0 { return msg } else { return nil }
                                }
                            }
                        }
                    }
                }) {
                    UserProfileItemView(user: user, userViewModel: userViewModel)
                }
                .disabled(user.id == userViewModel.activeAccount?.id)
            }
            
            Button(action: {
                switch addChildAction {
                case .showChildProfile:
                    navigationManager.showChildProfile = true
                case .showSubscriptionSheet:
                    showSubscriptionSheet = true
                case .disableButton:
                    break
                }
            }) {
                HStack(spacing: 16) {
                    Image(.addChild)
                        .resizable()
                        .frame(width: 36, height: 36)
                        .opacity(userViewModel.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel) ? 1 : 0.3)
                    
                    Text(userViewModel.addChildButtonText(subscriptionViewModel: subscriptionViewModel))
                        .foregroundColor(userViewModel.canAddMoreChildren(subscriptionViewModel: subscriptionViewModel) ? .black : .gray)
                        .lineLimit(1)
                        .customFont(style: .bodyLMediumTight)
                    Spacer()
                }
            }
            .frame(height: 40)
            .padding(.horizontal)
            .disabled(addChildAction == .disableButton)
            
            
            Divider()
                .padding(.horizontal)
            
            AccountRowView(
                icon: .accountMP,
                title: "Manage profile".localized,
                subtitle: userViewModel.user?.displayableName ?? "",
                onTap: {
                    userViewModel.openUserProfile = true
                }
            )
            
            AccountRowView(
                icon: .accountSettings,
                title: "AccountSettings".localized,
                onTap: {
                    navigationManager.showSettingsView = true
                }
            )
            AccountRowView(
                icon: .accountLogOut,
                title: "Log out".localized,
                onTap: { logOutTapped() }
            )
            .buttonStyle(BorderlessButtonStyle())
            .confirmationDialog(
                "LogOutConfirmationTitle".localized,
                isPresented: $showLogOutModal,
                titleVisibility: .visible
            ) {
                Button("LogOutButton".localized, role: .destructive) {
                    confirmLogOut()
                }
                Button("CancelButton".localized, role: .cancel) { }
            }
            
            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    hideKeyboard()
                }
            }
        }
        .padding(.top, 8)
        .frame(height: 369 + CGFloat(max(userViewModel.sortedAssociatedAccounts.count - 1, 0)) * 40)
        .background(Color.white)
        .cornerRadius(24)
        .padding(.horizontal)
        .fullScreenCover(isPresented: $navigationManager.showChildProfile) {
            ChildProfile()
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $userViewModel.openUserProfile, onDismiss: {
            subscriptionViewModel.showSubscriptionSheet = false
        }) {
            UserProfile()
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $navigationManager.showSettingsView) {
            SettingsView()
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $userViewModel.openLogIn) {
            LoginView(onFinish: {_ in })
        }
    }
    
    private func logOutTapped() {
        showLogOutModal = true
    }
    
    private func confirmLogOut() {
        Task {
            await signOutAndNavigate()
        }
    }
    
    private func signOutAndNavigate() async {
        await AuthManager().signOut() {
            chatViewModel.clearChatData()
            userViewModel.clearUserData()
            healthKitManager.reset()
            navigationManager.showAccountView = false
            
            DispatchQueue.main.async {
                userViewModel.openLogIn = true
            }
        }
    }
}
