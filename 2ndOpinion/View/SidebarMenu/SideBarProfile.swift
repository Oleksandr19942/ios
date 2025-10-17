//
//  SideBarProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI
import SwiftData

struct SideBarProfile: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    var user: UserDataModel
    var closeMenu: (Route) -> Void
    @Binding var selectedItem: Route
    var onRequestDeleteChat: (Chat) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ChatSearchHeaderView {
                withAnimation {
                    chatViewModel.showMenu = false
                }
                selectedItem = .chat
            }
            
            List {
                if !chatViewModel.expandSideBarToFullWidth {
                    SideBarMenuItemView(
                        icon: .sideBarChat,
                        title: "Chat2NDOpinion".localized,
                        navigationTarget: .chat,
                        closeMenu: closeMenu,
                        isSelected: selectedItem == .chat
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    .padding(.top, 8)
                    
                    SideBarMenuItemView(
                        icon: .sideBarNote,
                        title: "Notes".localized,
                        navigationTarget: .savedMessages,
                        closeMenu: closeMenu,
                        isSelected: selectedItem == .savedMessages
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    SideBarMenuItemView(
                        icon: .sideBarMr,
                        title: "MedicalRecords".localized,
                        navigationTarget: .medicalRecords,
                        closeMenu: closeMenu,
                        isSelected: selectedItem == .medicalRecords
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    VStack(spacing: 0) {
                        SideBarMenuItemView(
                            icon: .sideBarSumaries,
                            title: "summaries.title".localized,
                            navigationTarget: .soapNotes,
                            closeMenu: closeMenu,
                            isSelected: selectedItem == .soapNotes
                        )
                        Rectangle()
                            .fill(Color.grey242)
                            .frame(height: 1)
                            .padding(.vertical, 8)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)

                    ChatListView(
                        onDeleteRequested: { chat in
                            onRequestDeleteChat(chat)
                        }
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    
                } else {
                    ChatListView(onDeleteRequested: { chat in
                        Task {
                            await chatViewModel.deleteChatHandling(chat, createdUserID: userViewModel.activeAccount?.id)
                        }
                    })
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .refreshable {
                if let userId = userViewModel.user?.id {
                    try? await chatViewModel.searchChats(userId: userId)
                }
            }
            if !chatViewModel.expandSideBarToFullWidth {
                UserProfileMenuItemView(
                    user: user,
                    closeMenu: closeMenu,
                    showUserProfileSheet: $userViewModel.openUserProfile
                )
            }
        }
        .task {
            try? await chatViewModel.searchChats(userId: user.id)
        }
        .onChange(of: userViewModel.activeAccount?.id) {
            Task {
                try? await chatViewModel.searchChats(userId: user.id)
            }
        }
        .onChange(of: chatViewModel.showMenu) {
            if chatViewModel.showMenu, let userId = userViewModel.user?.id {
                Task {
                    try? await chatViewModel.searchChats(userId: userId)
                }
            }
        }
        .padding(.leading, 16)
        .background(Color.white.edgesIgnoringSafeArea(.all))
        .sheet(isPresented: $userViewModel.openUserProfile, onDismiss: {
            subscriptionViewModel.showSubscriptionSheet = false
        }) {
            if let user = userViewModel.user {
                UserProfile(user: user)
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

#Preview {
    @Previewable @State var openUserProfile: Bool = false
    @Previewable @State var selectedItem: Route = .chat
    @Previewable @State var showMenu: Bool = true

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

        let mockUser = UserDataModel(
            id: "123",
            displayName: "Test User",
            gender: "Female",
            birthday: "1990-01-01"
        )

        let closeMenuStub: (Route) -> Void = { _ in }

        return AnimatedSideBar(
            rotatesWhenExpands: false,
            disableInteraction: false,
            sideMenuWidth: 320,
            cornerRadius: 0,
            onSwipeLeft: {
                showMenu = false
            },
            showMenu: $showMenu
        ) { _ in
            Color.white.opacity(0.1)
        } menuView: { _ in
            SideBarProfile(
                user: mockUser,
                closeMenu: closeMenuStub,
                selectedItem: $selectedItem,
                onRequestDeleteChat: { _ in }
            )
        } background: {
            Color.gray.opacity(0.3)
        }
        .environmentObject(userViewModel)
        .environmentObject(chatViewModel)
        .environmentObject(subscriptionViewModel)
    }

    return makePreview()
}
