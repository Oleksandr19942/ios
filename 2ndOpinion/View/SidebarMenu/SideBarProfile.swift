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
    @State private var openSavedMessages = false
    @State private var showUserSelector = false
    @State private var showChildProfile = false
    @State private var showChatScreen = false
    @State private var accountCount: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            UserProfileMenuItemView(
                user: user,
                userViewModel: userViewModel,
                closeMenu: closeMenu,
                showUserSelector: $showUserSelector
            )
            SavedMessagesMenuItemView(closeMenu: closeMenu)
            //TODO: temporary hide Medical Records to deploy it to AppStore
            MedicalRecordsItemView(closeMenu: closeMenu)
            Spacer()
            SourcesSideBarView(closeMenu: closeMenu)
        }
        .padding(.top, 48)
        .padding(.horizontal, 16)
        .background(Color.white.edgesIgnoringSafeArea(.all))
    }
}

#Preview {
    @MainActor
    func makePreview() -> some View {
        let mockRepository = MockUserRepository()
        let userViewModel = UserViewModel(userRepository: mockRepository)
        let chatViewModel = ChatViewModel()

        let mockUser = UserDataModel(id: "123", displayName: "Test User", gender: "Female", birthday: "1990-01-01")

        let closeMenuStub: (NavigationTo) -> Void = { _ in }

        return SideBarProfile(
            user: mockUser,
            closeMenu: closeMenuStub
        )
        .environmentObject(userViewModel)
        .environmentObject(chatViewModel)
    }

    return makePreview()
}
