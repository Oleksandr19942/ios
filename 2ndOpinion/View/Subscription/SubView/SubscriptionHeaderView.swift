//
//  SubscriptionHeaderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SubscriptionHeaderView: View {
    @Binding var showSheet: Bool
    @EnvironmentObject var subscriptionViewModel: SubscriptionViewModel

    var body: some View {
        HStack {
            UniversalCircleButton(action: {
                showSheet = false
            }) {
                Image(.closeProfile)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
            }
            Spacer()
            UniversalWidthCircleButton(action: {
                Task {
                    await subscriptionViewModel.restorePurchases()
                }
            }) {
                Text("Restore".localized)
                    .customFont(style: .bodyLRegular)
                    .foregroundColor(.blue43)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
    }
}

#Preview {
    SubscriptionHeaderView(showSheet: .constant(true))
}
