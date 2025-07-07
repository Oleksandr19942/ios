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
    @State private var showSubscriptionSheet = false
    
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
                    HStack(spacing: 6) {
                        Text(userViewModel.user?.displayableName ?? "")
                            .customFont(style: TypographyStyle.h5Bold)
                            .lineLimit(2)
                        
                        if subscriptionViewModel.isPremiumUser {
                            Image(.pro)
                                .resizable()
                                .frame(width: 44, height: 20)
                        }
                    }
                    
                    Button(action: {
                        if subscriptionViewModel.isPremiumUser {
                            showUserSelector.toggle()
                        } else {
                            showSubscriptionSheet.toggle()
                        }
                    }) {
                        Text("Manage account")
                            .foregroundColor(Color("blue43"))
                            .customFont(style: TypographyStyle.bodySRegular)
                    }
                    .sheet(isPresented: $showUserSelector) {
                        SwitchProfileActionSheetContentView()
                    }
                    .sheet(isPresented: $showSubscriptionSheet) {
                        SubscriptionSheetView(showSheet: $showSubscriptionSheet)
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
