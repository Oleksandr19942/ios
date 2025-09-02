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
        ("lightbulb", "AdvancedModel".localized, "advanced_model_hint".localized),
        ("cangy", "ChildAccount".localized, "ChildAccountSubtitle".localized),
        ("wave", "VoiceChat".localized, "VoiceChatSubtitle".localized),
        ("stethoscope", "UnlimitedMedicalRecords".localized, "UnlimitedMedicalRecordsSubtitle".localized)
    ]
}

#Preview {
    SubscriptionFeaturesSectionView()
}
