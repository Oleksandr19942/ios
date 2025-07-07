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
    
    var body: some View {
        Button(action: {
            closeMenu(.profile)
        }) {
            HStack(spacing: 16) {
                Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(userViewModel.user?.displayableName ?? "")
                        .customFont(style: TypographyStyle.h5Bold)
                        .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                    
                    Button(action: {
                        showUserSelector.toggle()
                    }) {
                        Text("Manage account")
                            .foregroundColor(Color("blue43"))
                            .customFont(style: TypographyStyle.bodySRegular)
                    }
                    .sheet(isPresented: $showUserSelector) {
                        SwitchProfileActionSheetContentView()
                    }
                }
                Spacer()
//                Image(systemName: "chevron.down")
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding(.trailing)
            .padding(.top)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
