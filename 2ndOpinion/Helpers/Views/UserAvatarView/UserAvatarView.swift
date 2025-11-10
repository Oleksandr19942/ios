//
//  UserAvatarView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.11.2025.
//

import SwiftUI

struct UserAvatarView: View {
    @EnvironmentObject var userViewModel: UserViewModel

    var body: some View {
        HStack() {
            if let avatarImage = userViewModel.user?.avatar?.toImage() {
                Image(uiImage: avatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Circle()
                        .fill(Color(.grey))
                        .frame(width: 36, height: 36)
                    
                    Text(userViewModel.user?.initials ?? "")
                        .foregroundColor(.grey153)
                        .customFont(style: .bodyLRegular)
                }
                .overlay(
                    Circle()
                        .strokeBorder(Color.grey224, lineWidth: 1)
                )
            }
        }
        .padding(.leading)
    }
}
