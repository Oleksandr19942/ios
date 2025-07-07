//
//  MyNotesMenuItemView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.07.2025.
//


import SwiftUI

struct MyNotesMenuItemView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @Binding var showSubscriptionSheet: Bool
    let closeMenu: (NavigationTo) -> Void

    var body: some View {
        Button(action: {
            if subscriptionViewModel.isPremiumUser {
                closeMenu(.savedMessages)
            } else {
                showSubscriptionSheet = true
            }
        }) {
            HStack(spacing: 12) {
                Image(.sideBarNote)
                Text("My Notes")
                    .customFont(style: TypographyStyle.bodyLRegular)

                Spacer()

                if subscriptionViewModel.isPremiumUser {
                    Image(.pro)
                        .resizable()
                        .frame(width: 52, height: 24)
                }
            }
            .padding(.trailing)
            .padding(.top, 8)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white))
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                .presentationDragIndicator(.visible)
        }
    }
}
