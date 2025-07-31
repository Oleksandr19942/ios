//
//  SubscriptionFeaturesSectionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct SubscriptionFeaturesSectionView: View {
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(features.indices, id: \.self) { index in
                    let feature = features[index]
                    
                    SubscriptionFeatureRowView(
                        imageName: feature.imageName,
                        title: feature.title,
                        subtitle: feature.subtitle
                    )
                    
                    if index != features.count - 1 {
                        divider
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.grey224, lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private var divider: some View {
        Divider()
            .background(Color.grey224)
            .frame(height: 0.5)
    }
    
    private var features: [(imageName: String, title: String, subtitle: String?)] = [
        ("lightbulb", "Advanced model", nil),
        ("cangy", "Child account", "Create child profiles and get support tailored to their unique health needs."),
        ("wave", "Voice chat", "Get things done faster by speaking directly to the AI."),
        ("stethoscope", "Unlimited medical records", "Store as many medical records as you need to receive smarter assistance.")
    ]
}

#Preview {
    SubscriptionFeaturesSectionView()
}
