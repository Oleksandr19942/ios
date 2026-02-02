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
    @ObservedObject var userViewModel: UserViewModel
    @ObservedObject var chatViewModel: ChatViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    var user: UserDataModel
    var closeMenu: (Route) -> Void
    @Binding var selectedItem: Route
    var onRequestDeleteChat: (ChatData) -> Void
    var onRequestRenameChat: (ChatData) -> Void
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
                                await chatViewModel.createAndSetupChat(for: createdUserID)
                                closeMenu(route)
                            }
                            
                        },
                        isSelected: {
                            if let firstChat = chatViewModel.chats.last,
                               let selectedChat = chatViewModel.chat {
                                return firstChat.id == selectedChat.id && selectedItem == .chat
                            }
                            return false
                        }()
                    )
                    .equatable()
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
                    .equatable()
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    SideBarMenuItemView(
                        icon: .sideBarMr,
                        title: "MedicalRecords".localized,
                        navigationTarget: .medicalRecords,
                        closeMenu: closeMenu,
                        isSelected: selectedItem == .medicalRecords
                    )
                    .equatable()
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    SideBarMenuItemView(
                        icon: .sideBarSumaries,
                        title: "summaries.title".localized,
                        navigationTarget: .soapNotes,
                        closeMenu: closeMenu,
                        isSelected: selectedItem == .soapNotes
                    )
                    .equatable()
                    .listRowInsets(EdgeInsets())
                    .listRowSeparator(.hidden)
                    
                    VStack(spacing: 0) {
                        SideBarMenuItemView(
                            icon: .sideBarLibrary,
                            title: "Library".localized,
                            navigationTarget: .library,
                            closeMenu: closeMenu,
                            isSelected: selectedItem == .library
                        )
                        .equatable()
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
                    Color.clear
                           .frame(height: 30) 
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
                    await chatViewModel.fetchChats(userId)
                }
            }
        }
        .task {
            await chatViewModel.fetchChats(user.id)
        }
        .task(id: chatViewModel.showMenu) {
            if chatViewModel.showMenu {
                try? await Task.sleep(nanoseconds: 100_000_000)
                await chatViewModel.fetchChats(user.id)
            }
        }
        .padding(.leading, 16)
        .background(Color.white.edgesIgnoringSafeArea(.all))
        .sheet(isPresented: $userViewModel.openUserProfile, onDismiss: {
            subscriptionViewModel.showSubscriptionSheet = false
        }) {
            UserProfile()
                .presentationDragIndicator(.visible)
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
                                          chatViewModel: chatViewModel,
                                          networkMonitor: networkMonitor)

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
                userViewModel: userViewModel,
                chatViewModel: chatViewModel,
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
