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

    @State private var avatarImage: UIImage?

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack(spacing: 16) {
                    if let avatarImage {
                        Image(uiImage: avatarImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 40, height: 40)
                            .clipShape(Circle())
                    } else {
                        ZStack {
                            Circle()
                                .fill(Color(.grey))
                                .frame(width: 40, height: 40)
                            
                            Text(user.initials)
                                .foregroundColor(Color.black.opacity(0.56))
                                .customFont(style: .bodyLRegular)
                        }
                        .overlay(
                            Circle()
                                .strokeBorder(Color.grey224, lineWidth: 1)
                        )
                    }
                    
                    let displayName = user.displayName ?? "\(user.firstName ?? "") \(user.lastName ?? "")"
                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayName)
                            .foregroundColor(Color.black)
                            .customFont(style: .bodyLMedium)
                            .lineLimit(1)
                        if let accountType = user.accountType, accountType == .main {
                            Text("Main profile".localized)
                                .customFont(style: .bodySRegular)
                                .foregroundColor(Color.black.opacity(0.56))
                        }
                        if let accountType = user.accountType, accountType == .child {
                            Text("Child profile".localized)
                                .customFont(style: .bodySRegular)
                                .foregroundColor(Color.black.opacity(0.56))
                        }
                    }
                    Spacer()
                    
                    if user.id == userViewModel.user?.id {
                        Image(.checkmarkSwitchAcc)
                            .resizable()
                            .frame(width: 24, height: 24)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 48, alignment: .center)
        .task(id: effectiveAvatar) {
            avatarImage = await AvatarStorageService.loadImage(from: effectiveAvatar, userID: user.id)
        }
        .onChange(of: userViewModel.user?.avatar) { _, _ in
            guard user.id == userViewModel.user?.id else { return }
            Task {
                avatarImage = await AvatarStorageService.loadImage(from: effectiveAvatar, userID: user.id)
            }
        }
    }

    // When this row belongs to the currently signed-in user, prefer userViewModel.user.avatar
    // because it is updated immediately after a save while the Amplify User object lags behind.
    private var effectiveAvatar: String? {
        user.id == userViewModel.user?.id ? (userViewModel.user?.avatar ?? user.avatar) : user.avatar
    }
}
