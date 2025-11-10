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
    var onRequestRenameChat: (Chat) -> Void
    var onAccountTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                SideBarHeaderView(onAccountTap: onAccountTap)
                    .opacity(chatViewModel.expandSideBarToFullWidth ? 0 : 1)
                
                ChatSearchHeaderView()
                    .opacity(chatViewModel.expandSideBarToFullWidth ? 1 : 0)
            }
            .animation(.easeInOut(duration: 0.2), value: chatViewModel.expandSideBarToFullWidth)


            List {
                if !chatViewModel.expandSideBarToFullWidth {
                    SideBarMenuItemView(
                        icon: .sideBarChat,
                        title: "new_chat".localized,
                        navigationTarget: .chat,
                        closeMenu: { route in
                            guard let createdUserID = userViewModel.activeAccount?.id else { return }
                            Task { @MainActor in
                                if !chatViewModel.messagesData.isEmpty {
                                    await chatViewModel.createAndSetupChat(for: createdUserID)
                                } else {
                                    await chatViewModel.createAndSetupChat(
                                        for: createdUserID,
                                        onlyIfMessagesExist: true
                                    )
                                }
                                closeMenu(route)
                            }
                            
                        },
                        isSelected: {
                            if let firstChat = chatViewModel.allChats.first,
                               let selectedChat = chatViewModel.chat {
                                return firstChat.id == selectedChat.id && selectedItem == .chat
                            }
                            return false
                        }()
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
                    
//                    SideBarMenuItemView(
//                        icon: .sideBarHealth,
//                        title: "Health profile".localized,
//                        navigationTarget: .health,
//                        closeMenu: closeMenu,
//                        isSelected: selectedItem == .health
//                    )
//                    .listRowInsets(EdgeInsets())
//                    .listRowSeparator(.hidden)
                    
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

                    Text("CONVERSATIONS".localized)
                        .customFont(style: .bodyMMedium)
                        .foregroundColor(Color.black.opacity(0.56))
                        
                    ChatListView(
                        selectedItem: selectedItem,
                        onDeleteRequested: { chat in onRequestDeleteChat(chat) },
                        onRenameRequested: { chat in onRequestRenameChat(chat) },
                        onSelectChat: { _ in selectedItem = .chat },
                        isCompactPreview: true
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                } else {
                    ChatListView(
                        selectedItem: selectedItem,
                        onDeleteRequested: { chat in onRequestDeleteChat(chat) },
                        onRenameRequested: { chat in onRequestRenameChat(chat) },
                        onSelectChat: { _ in selectedItem = .chat },
                        isCompactPreview: false
                    )
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    Color.clear
                        .frame(height: UIScreen.main.bounds.height / 2)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .refreshable {
                if let userId = userViewModel.user?.id {
                    try? await chatViewModel.searchChats(userId: userId)
                }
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
                onRequestDeleteChat: { _ in },
                onRequestRenameChat: { _ in },
                onAccountTap: {}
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
