//
//  FeatureDescriptionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct FeatureDescriptionView: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .customFont(style: .h2Semi)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .foregroundColor(Color.black.opacity(0.56))
                .customFont(style: .bodyXLRegular)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    FeatureDescriptionView(
        title: "ConnectAppleHealth",
        subtitle: "AppleHealthAccessInfo"
    )
}

