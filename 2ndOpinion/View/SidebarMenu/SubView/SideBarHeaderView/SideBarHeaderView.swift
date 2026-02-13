//
//  SideBarHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 05.11.2025.
//

import SwiftUI

struct SideBarHeaderView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @EnvironmentObject var chatViewModel: ChatViewModel
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    
    var onAccountTap: () -> Void
    
    var body: some View {
        HStack(spacing: 8) {
            if let avatarImage = userViewModel.user?.avatar?.toImage() {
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
                    
                    Text(userViewModel.user?.initials ?? "")
                        .foregroundColor(.grey153)
                        .customFont(style: .bodyLRegular)
                }
                .overlay(
                    Circle()
                        .strokeBorder(Color.grey224, lineWidth: 1)
                )
            }
            
            HStack(spacing: 6) {
                Text(userViewModel.user?.displayableName ?? "")
                    .customFont(style: .bodyLMedium)
                    .lineLimit(1)
                
                if subscriptionViewModel.isPremiumUser {
                    Image(.pro)
                        .resizable()
                        .frame(width: 44, height: 20)
                }
            }
            .layoutPriority(1)
            
            Image(.arrowDown)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundColor(.gray)
                .padding(.trailing)
            
            Spacer()
            
            Button {
                withAnimation {
                    chatViewModel.expandSideBarToFullWidth = true
                }
            } label: {
                Image(.search)
                    .frame(width: 24, height: 24)
                    .padding(.trailing)
            }
        }
        .contentShape(Rectangle())
        .padding(.top, UIApplication.topSafeAreaInset)
        .onTapGesture {
            onAccountTap()
            chatViewModel.showMenu = false
        }
    }
}
