//
//  UserProfileMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 13.05.2025.
//

import SwiftUI

struct UserProfileMenuItemView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    let user: UserDataModel
    @ObservedObject var userViewModel: UserViewModel
    let closeMenu: (Route) -> Void
    @Binding var showUserSelector: Bool
    @Binding var showUserProfileSheet: Bool
    @State private var showSubscriptionSheet = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                if let avatarImage = user.avatar?.toImage() {
                    Image(uiImage: avatarImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(.grey))
                            .frame(width: 44, height: 44)
                        
                        Text(userViewModel.user?.initials ?? "")
                            .foregroundColor(.grey153)
                            .customFont(style: .bodyLRegular)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.grey224, lineWidth: 1)
                    )
                }

                VStack(alignment: .leading, spacing: 2) {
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

                    Text({
                        switch user.accountType {
                        case .child:
                            return "ChildAccount".localized
                        case .main, .none:
                            return "MainAccount".localized
                        }
                    }())
                    .customFont(style: .bodyMRegular)
                    .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .padding(.trailing)
            }
            .padding(.horizontal, 8)
            .contentShape(Rectangle())
            .onTapGesture {
                showUserProfileSheet = true
            }

            Button(action: {
                if subscriptionViewModel.isPremiumUser {
                    showUserSelector.toggle()
                } else {
                    showSubscriptionSheet.toggle()
                }
            }) {
                Text("SwitchAccount".localized)
                    .customFont(style: .buttonL)
                    .foregroundColor(.black)
                    .frame(height: 44)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.grey224, lineWidth: 1)
                    )
            }
            .padding(.horizontal, 8)
            .sheet(isPresented: $showUserSelector) {
                SwitchProfileActionSheetContentView()
            }
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                    .presentationDragIndicator(.visible)
            }
        }
        .frame(height: 112)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.grey224, lineWidth: 1)
                .background(Color.white.cornerRadius(24))
        )
    }
}
