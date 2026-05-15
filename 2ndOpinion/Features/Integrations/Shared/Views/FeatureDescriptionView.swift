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
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 32, weight: .semibold))
                .kerning(0.5)
                .foregroundColor(Constants.ForegroundForegroundPrimary)

            Text(subtitle)
                .font(.system(size: 17, weight: .regular))
                .lineSpacing(7)
                .foregroundColor(Constants.ForegroundForegroundSecondary)
        }
        .padding(.top, 24)
    }
}

#Preview {
    FeatureDescriptionView(
        title: "ConnectAppleHealth",
        subtitle: "AppleHealthAccessInfo"
    )
}
