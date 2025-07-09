//
//  SideBarProfile.swift
//  2ndOpinion
//
//  Created by Nikandr on 08.07.2024.
//

import Foundation
import SwiftUI

struct SideBarProfile: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    var user: UserDataModel
    var closeMenu: (NavigationTo) -> Void
    @Binding var selectedItem: NavigationTo
    @Binding var openUserProfile: Bool
    @State private var openSavedMessages = false
    @State private var showUserSelector = false
    @State private var showChildProfile = false
    @State private var showChatScreen = false
    @State private var showSubscriptionSheet = false
    @State private var accountCount: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            UserProfileMenuItemView(
                user: user,
                userViewModel: userViewModel,
                closeMenu: closeMenu,
                showUserSelector: $showUserSelector,
                showUserProfileSheet: $openUserProfile
            )
            
            SideBarMenuItemView(
                icon: .sideBarChat,
                title: "Chat 2ND Opinion",
                navigationTarget: .chat,
                closeMenu: closeMenu,
                isSelected: selectedItem == .chat
            )
            .padding(.top, 8)

            SideBarMenuItemView(
                icon: .sideBarNote,
                title: "My Notes",
                navigationTarget: .savedMessages,
                closeMenu: closeMenu,
                isSelected: selectedItem == .savedMessages
            )

            SideBarMenuItemView(
                icon: .sideBarMr,
                title: "Medical Records",
                navigationTarget: .medicalRecords,
                closeMenu: closeMenu,
                isSelected: selectedItem == .medicalRecords
            )

            SideBarMenuItemView(
                icon: .sideBarSource,
                title: "Sources",
                navigationTarget: .sources,
                closeMenu: closeMenu,
                isSelected: selectedItem == .sources
            )
            Spacer()
            
            Image(._2NdPro)
                .resizable()
                .frame(height: 196)
                .frame(maxWidth: .infinity)
                .clipped()
                .onTapGesture {
                    showSubscriptionSheet = true
                }
                .padding(.bottom, 50)
                .sheet(isPresented: $showSubscriptionSheet) {
                    SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                        .presentationDragIndicator(.visible)
                }
        }
        .padding(.top, 48)
        .padding(.horizontal, 8)
        .background(Color.white.edgesIgnoringSafeArea(.all))
    }
}

//#Preview {
//    @MainActor
//    func makePreview() -> some View {
//        let mockRepository = MockUserRepository()
//        let userViewModel = UserViewModel(userRepository: mockRepository)
//        let chatViewModel = ChatViewModel()
//
//        let mockUser = UserDataModel(id: "123", displayName: "Test User", gender: "Female", birthday: "1990-01-01")
//
//        let closeMenuStub: (NavigationTo) -> Void = { _ in }
//
//        return SideBarProfile(
//            user: mockUser,
//            closeMenu: closeMenuStub,
//            editProfile: { }
//        )
//        .environmentObject(userViewModel)
//        .environmentObject(chatViewModel)
//    }
//
//    return makePreview()
//}
