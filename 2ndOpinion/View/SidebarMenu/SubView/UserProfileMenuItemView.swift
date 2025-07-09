//
//  UserProfileMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct UserProfileMenuItemView: View {
    let user: UserDataModel
    @ObservedObject var userViewModel: UserViewModel
    let closeMenu: (NavigationTo) -> Void
    @Binding var showUserSelector: Bool
    @Binding var showUserProfileSheet: Bool
    
    var body: some View {
        Button(action: {
            showUserProfileSheet = true
        }) {
            HStack(spacing: 16) {
                Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(userViewModel.user?.displayableName ?? "")
                        .customFont(style: TypographyStyle.bodyMMedium)
                        .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                    
                    Button(action: {
                        showUserSelector.toggle()
                    }) {
                        Text("Manage account")
                            .foregroundColor(Color.blue43)
                            .customFont(style: TypographyStyle.bodySMedium)
                    }
                    .sheet(isPresented: $showUserSelector) {
                        SwitchProfileActionSheetContentView()
                    }
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 8)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
