//
//  SubscriptionSheetView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.07.2025.
//

import SwiftUI

struct SubscriptionSheetView: View {
    @Binding var showSheet: Bool
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel

    var body: some View {
        VStack(spacing: 16) {
            SubscriptionHeaderView(showSheet: $showSheet)

            Image(.sbPro)
                .resizable()
                .scaledToFit()
                .frame(height: 180)
                .padding(.horizontal, 16)

            SubscriptionFeaturesSectionView()
            Spacer()
            SubscriptionButtonView()
            Text("Auto-renews for $25.99/year until canceled")
                .customFont(style: TypographyStyle.bodyMRegular)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.bottom, 25)
        }
        .padding(.top, 16)
        .background(Color(hex: "#F6F6F6").ignoresSafeArea())
        .onChange(of: subscriptionViewModel.isPremiumUser) { isPremium in
            if isPremium { showSheet = false }
        }
    }
}

#Preview {
    SubscriptionSheetView(showSheet: .constant(true))
}
