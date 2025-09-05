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
            Button(action: {
                showSheet = false
            }) {
                Image(.closeProfile)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .padding(16)
            }

            Spacer()

            Button(action: {
                Task {
                    await subscriptionViewModel.restorePurchases()
                }
            }) {
                Text("Restore".localized)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.blue43)
                    .padding(.trailing, 16)
            }
        }
        .padding(.top, 16)
    }
}

#Preview {
    SubscriptionHeaderView(showSheet: .constant(true))
}
