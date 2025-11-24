//
//  SubscriptionPromoBannerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.07.2025.
//

import SwiftUI

struct SubscriptionPromoBannerView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @State private var showSubscriptionSheet = false

    var body: some View {
        if !subscriptionViewModel.isPremiumUser {
            VStack(alignment: .leading) {
                HStack() {
                    Image(.sbProSb)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                    
                    VStack(alignment: .leading ,spacing: 2) {
                        Text("2ND Opinion Pro".localized)
                            .customFont(style: .bodyLSemibold)
                        
                        Text("Unlock advanced capabilities.".localized)
                            .customFont(style: .bodyMRegular)
                            .foregroundColor(Color(hex: "#2B99D2"))
                        
                    }
                }
                Button(action: {
                    showSubscriptionSheet = true
                }) {
                    Text("LearnMore".localized)
                        .customFont(style: .buttonL)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color(hex: "#2B99D2"))
                        .cornerRadius(12)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .frame(height: 124)
            .background(
                Color.white
                    .cornerRadius(16)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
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
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .sheet(isPresented: $showSubscriptionSheet) {
                SubscriptionSheetView(showSheet: $showSubscriptionSheet)
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

#Preview {
    SubscriptionPromoBannerView()
}
