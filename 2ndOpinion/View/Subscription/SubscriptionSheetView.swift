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
        ZStack {
            VStack {
                SubscriptionHeaderView(showSheet: $showSheet)
                ProHeaderView()
                SubscriptionFeaturesSectionView()
                Spacer()
                SubscriptionButtonView()
                SubscriptionLinksView()
            }
            .background(Color(hex: "#F6F6F6").ignoresSafeArea())
            .onChange(of: subscriptionViewModel.isPremiumUser) { isPremium in
                if isPremium { showSheet = false }
            }
            
            if subscriptionViewModel.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                CustomProgressView()
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    SubscriptionSheetView(showSheet: .constant(true))
}
