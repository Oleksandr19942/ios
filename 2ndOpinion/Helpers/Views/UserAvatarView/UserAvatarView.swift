//
//  UserAvatarView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.11.2025.
//

import SwiftUI

struct UserAvatarView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    var size: CGFloat = 36

    var body: some View {
        Group {
            if let avatarImage = userViewModel.user?.avatar?.toImage() {
                Image(uiImage: avatarImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                ZStack {
                    Text(userViewModel.user?.initials ?? "")
                        .foregroundColor(.grey153)
                        .customFont(style: .bodyLRegular)
                }
            }
        }
    }
}
