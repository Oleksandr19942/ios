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
    let closeMenu: (NavigationTo) -> Void
    @Binding var showUserSelector: Bool
    @Binding var showUserProfileSheet: Bool
    @State private var showSubscriptionSheet = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                Image(uiImage: user.avatar?.toImage() ?? .avatarNotSet)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(userViewModel.user?.displayableName ?? "")
                            .customFont(style: TypographyStyle.bodyLMedium)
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
                            return "Child account"
                        case .main, .none:
                            return "Main account"
                        }
                    }())
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .contentShape(Rectangle())
            .onTapGesture {
                showUserProfileSheet = true
            }

            Button(action: {
                showUserSelector.toggle()
//                if subscriptionViewModel.isPremiumUser {
//                    showUserSelector.toggle()
//                } else {
//                    showSubscriptionSheet.toggle()
//                }
            }) {
                Text("Switch account")
                    .customFont(style: TypographyStyle.buttonL)
                    .foregroundColor(.black)
                    .frame(height: 44)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.grey224, lineWidth: 1)
                    )
            }
            .padding(.horizontal)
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
