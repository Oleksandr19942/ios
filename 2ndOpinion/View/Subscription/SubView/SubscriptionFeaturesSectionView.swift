//
//  SubscriptionFeaturesSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SubscriptionFeaturesSectionView: View {
    var body: some View {
        VStack(spacing: 0) {
            SubscriptionFeatureRowView(
                imageName: "lightbulb",
                title: "Advanced model"
            )
            divider

            SubscriptionFeatureRowView(
                imageName: "cangy",
                title: "Child account",
                subtitle: "Create child profiles and get support tailored to their unique health needs."
            )
            divider

            SubscriptionFeatureRowView(
                imageName: "wave",
                title: "Voice chat",
                subtitle: "Get things done faster by speaking directly to the AI."
            )
            divider

            SubscriptionFeatureRowView(
                imageName: "stethoscope",
                title: "Unlimited medical records",
                subtitle: "Store as many medical records as you need to receive smarter assistance."
            )
        }
        .frame(height: 368)
        .background(Color.white)
        .cornerRadius(15)
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.grey224, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var divider: some View {
        Divider()
            .background(Color.grey224)
            .frame(height: 0.5)
    }
}

#Preview {
    SubscriptionFeaturesSectionView()
}
