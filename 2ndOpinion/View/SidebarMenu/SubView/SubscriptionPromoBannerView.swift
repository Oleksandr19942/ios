//
//  SubscriptionPromoBannerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.07.2025.
//

import SwiftUI

struct SubscriptionPromoBannerView: View {
    @Binding var showSubscriptionSheet: Bool

    var body: some View {
        VStack(spacing: 16) {
            Image(.sbProSb)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)

            VStack(spacing: 4) {
                HStack(spacing: 0) {
                    Text("Get 2ND Opinion ")
                        .customFont(style: TypographyStyle.h5Bold)

                    Text("Pro")
                        .customFont(style: TypographyStyle.h5Bold)
                        .foregroundColor(Color(hex: "#2B99D2"))
                }
                .multilineTextAlignment(.center)

                Text("Go beyond the limits and unlock 2ND")
                    .multilineTextAlignment(.center)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.gray)
                Text("Opinion advanced capabilities.")
                    .multilineTextAlignment(.center)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.gray)
            }

            Button(action: {
                showSubscriptionSheet = true
            }) {
                Text("Learn more")
                    .customFont(style: TypographyStyle.buttonL)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(hex: "#2B99D2"))
                    .cornerRadius(12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
        .background(
            Color.white
                .cornerRadius(24)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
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
        .sheet(isPresented: $showSubscriptionSheet) {
            SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                .presentationDragIndicator(.visible)
        }
    }
}

