//
//  SwitchProfileActionSheetContentView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI
import SwiftData

struct SwitchProfileActionSheetContentView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var medicalRecordsViewModel: MedicalRecordsViewModel
    @State private var showChildProfile = false
    @State private var showSubscriptionSheet = false
    
    var dynamicHeight: CGFloat {
        let itemHeight: CGFloat = 60
        let addChildHeight: CGFloat = 45
        let headerHeight: CGFloat = 50
        let padding: CGFloat = 42
        let count = userViewModel.sortedAssociatedAccounts.count
        return CGFloat(count) * itemHeight + addChildHeight + headerHeight + padding
    }
    
    private var addChildAction: AddChildAction {
        userViewModel.handleAddChildButton(subscriptionViewModel: subscriptionViewModel)
    }
    
    var body: some View {
        VStack {
            Text("AccountsCenter".localized)
                .customFont(style: .bodyLExact)
                .padding(.vertical, 12)
            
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
                                    await MainActor.run {
                                        chatViewModel.clearChatData()
                                        chatViewModel.stopListening()
                                        chatViewModel.showMenu = false
                                        userViewModel.stopUserSubscription()
                                        medicalRecordsViewModel.clearRecords()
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
                            
                            if user.id != userViewModel.sortedAssociatedAccounts.last?.id {
                                Divider()
                            }
                        }
                        
                        Divider()
                        
                        Button(action: {
                            switch addChildAction {
                            case .showChildProfile:
                                showChildProfile = true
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
        .fullScreenCover(isPresented: $userViewModel.showChatScreen) {
            ChatView()
        }
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    @MainActor
    func makePreview() -> some View {
        let mockRepository = MockUserRepository()
        let container = try! ModelContainer(for: ChatDataMessage.self)
        let context = ModelContext(container)
        let networkMonitor = NetworkMonitor()
        let chatViewModel = ChatViewModel(modelContext: context, networkMonitor: networkMonitor)
        let subscriptionViewModel = SubscriptionViewModel()
        let userViewModel = UserViewModel(userRepository: mockRepository,
                                          chatViewModel: chatViewModel)

        userViewModel.associatedAccounts = [
            User(id: "1", displayName: "Alice Test"),
            User(id: "2", displayName: "Bob Test")
        ]
        userViewModel.isLoading = false
        userViewModel.isProfileComplete = true
        userViewModel.user = UserDataModel(id: "1", displayName: "Alice Test")

        return SwitchProfileActionSheetContentView()
            .environmentObject(userViewModel)
            .environmentObject(chatViewModel)
            .environmentObject(subscriptionViewModel)
    }

    return makePreview()
}
