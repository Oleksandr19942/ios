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
        VStack() {
            SubscriptionHeaderView(showSheet: $showSheet)
            
            Image(.sbPro)
                .resizable()
                .scaledToFit()
                .frame(height: 180)
                .padding(.horizontal, 16)
            SubscriptionFeaturesSectionView()
            Spacer()
            SubscriptionButtonView()
            if let product = subscriptionViewModel.products.first {
                Text("AutoRenews".localized + " \(product.displayPrice)/\(product.subscription?.subscriptionPeriod.unit.localizedString() ?? "period") " + "UntilCanceled".localized)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
            }
            SubscriptionLinksView()
        }
        .background(Color(hex: "#F6F6F6").ignoresSafeArea())
        .onChange(of: subscriptionViewModel.isPremiumUser) { isPremium in
            if isPremium { showSheet = false }
        }
    }
}

#Preview {
    SubscriptionSheetView(showSheet: .constant(true))
}
