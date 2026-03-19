//
//  SubscriptionPromoBannerView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.07.2025.
//

import SwiftUI

struct SubscriptionPromoBannerView: View {
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel
    @State private var showSubscriptionSheet = false
    
    var body: some View {
        if !subscriptionViewModel.isPremiumUser {
            Button(action: {
                showSubscriptionSheet = true
            }) {
                HStack(alignment: .center) {
                    Image(.sbProSb)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("2ND Opinion Pro".localized)
                            .customFont(style: .bodyLSemibold)
                        
                        Text("Unlock advanced capabilities.".localized)
                            .lineLimit(1)
                            .customFont(style: .bodyMRegular)
                            .foregroundColor(Color(hex: "#2B99D2"))
                    }
                    
                    Spacer()
                    
                    Text("Get".localized)
                        .customFont(style: .buttonL)
                        .foregroundColor(.white)
                        .frame(width: 49, height: 32)
                        .background(Color(hex: "#2B99D2"))
                        .cornerRadius(12)
                }
                .padding(.horizontal, 16)
                .frame(height: 76)
                .frame(maxWidth: .infinity)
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
                .contentShape(RoundedRectangle(cornerRadius: 24))
            }
            .buttonStyle(.plain)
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
