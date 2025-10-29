//
//  SubscriptionRowView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 20.08.2025.
//


import SwiftUI

struct SubscriptionRowView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    private var cornerRadius: CGFloat {
        if #available(iOS 26, *) {
            return 30
        } else {
            return 12
        }
    }
    
    var body: some View {
        if !subscriptionViewModel.isPremiumUser {
            HStack {
                Image(.sbProSb)
                    .frame(width: 32, height: 32)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("2ND Opinion Pro")
                        .customFont(style: TypographyStyle.bodyLSemibold)
                    Text("Unlock advanced capabilities.".localized)
                        .customFont(style: TypographyStyle.bodyMRegular)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if !subscriptionViewModel.isPremiumUser {
                    subscriptionViewModel.showSubscriptionSheet = true
                }
            }
            .frame(maxWidth: .infinity, minHeight: 68)
            .padding(.horizontal)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(hex: "#00D5BE"),
                                        Color(hex: "#00D3F2"),
                                        Color(hex: "#00A6F4")
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .navigationDestination(isPresented: $subscriptionViewModel.showSubscriptionSheet) {
                SubscriptionSheetView(showSheet: $subscriptionViewModel.showSubscriptionSheet)
                    .presentationDragIndicator(.visible)
                    .environmentObject(subscriptionViewModel)
            }
        }
    }
}
