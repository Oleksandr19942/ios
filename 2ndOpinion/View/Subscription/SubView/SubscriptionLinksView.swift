//
//  SubscriptionLinksView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 02.08.2025.
//


import SwiftUI

struct SubscriptionLinksView: View {
    var body: some View {
        HStack(spacing: 24) {
            Button(action: {
                guard let url = URL(string: Constants.terms) else { return }
                UIApplication.shared.open(url)
            }) {
                Text("Terms of Service")
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.blue43)
            }

            Button(action: {
                guard let url = URL(string: Constants.privacy) else { return }
                UIApplication.shared.open(url)
            }) {
                Text("Privacy Policy")
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.blue43)
            }
        }
        .padding(.bottom, 8)
    }
}
