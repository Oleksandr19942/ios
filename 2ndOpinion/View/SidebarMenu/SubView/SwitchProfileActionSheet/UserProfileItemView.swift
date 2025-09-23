//
//  UserProfileItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct UserProfileItemView: View {
    let user: User
    @ObservedObject var userViewModel: UserViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack(spacing: 16) {
                    if let avatarImage = user.avatar?.toImage() {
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
                    
                    let displayName = user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")"
                    Text(displayName)
                        .foregroundColor(Color.black)
                        .customFont(style: .bodyLMediumTight)
                    
                    Spacer()
                    
                    if user.id == userViewModel.activeAccount?.id ||
                        user.id == UserDefaults.standard.string(forKey: "activeUserID") {
                        Image(.checkmarkSwitchAcc)
                            .resizable()
                            .frame(width: 20, height: 20)
                    }
                }
            }
        }
        .padding(.top, 8)
        .padding(.horizontal, 16)
    }
}
