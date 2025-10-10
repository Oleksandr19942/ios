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
    @State private var showUserSelector = false
    @State private var showChildProfile = false
    @State private var showChatScreen = false
    @State private var showSubscriptionSheet = false
    @State private var accountCount: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SecondOpinionLogoView()
            SideBarMenuItemView(
                icon: .sideBarChat,
                title: "Chat2NDOpinion".localized,
                navigationTarget: .chat,
                closeMenu: closeMenu,
                isSelected: selectedItem == .chat
            )
            .padding(.top)

            SideBarMenuItemView(
                icon: .sideBarNote,
                title: "Notes".localized,
                navigationTarget: .savedMessages,
                closeMenu: closeMenu,
                isSelected: selectedItem == .savedMessages
            )
            
            SideBarMenuItemView(
                icon: .sideBarMr,
                title: "MedicalRecords".localized,
                navigationTarget: .medicalRecords,
                closeMenu: closeMenu,
                isSelected: selectedItem == .medicalRecords
            )
            
            SideBarMenuItemView(
                icon: .sideBarSumaries,
                title: "summaries.title".localized,
                navigationTarget: .soapNotes,
                closeMenu: closeMenu,
                isSelected: selectedItem == .soapNotes
            )
            
            SideBarMenuItemView(
                icon: .sideBarSource,
                title: "Sources".localized,
                navigationTarget: .sources,
                closeMenu: closeMenu,
                isSelected: selectedItem == .sources
            )
            Spacer()
            
            if !subscriptionViewModel.isPremiumUser {
                SubscriptionPromoBannerView(showSubscriptionSheet: $showSubscriptionSheet)
            }
            
            UserProfileMenuItemView(
                user: user,
                userViewModel: userViewModel,
                closeMenu: closeMenu,
                showUserSelector: $showUserSelector,
                showUserProfileSheet: $userViewModel.openUserProfile
            )
            .padding(.bottom, 50)
            .padding(.top)
        }
        .padding(.horizontal, 16)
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
                selectedItem: $selectedItem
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
