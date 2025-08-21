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
                Text("TermsOfService".localized)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.blue43)
            }

            Button(action: {
                guard let url = URL(string: Constants.privacy) else { return }
                UIApplication.shared.open(url)
            }) {
                Text("PrivacyPolicy".localized)
                    .customFont(style: TypographyStyle.bodyMRegular)
                    .foregroundColor(.blue43)
            }
        }
        .padding(.bottom, 8)
    }
}
