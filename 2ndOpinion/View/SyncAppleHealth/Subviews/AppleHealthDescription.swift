//
//  AppleHealthDescription.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct AppleHealthDescription: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Connect Apple Health")
                .customFont(style: TypographyStyle.h2BoldCenter)
                .multilineTextAlignment(.center)

            Text("Access to Apple Health would improve the recommendations and diagnosis provided by \n2ND Opinion.")
                .foregroundColor(Color(hex: "#999999"))
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }
}

#Preview {
    AppleHealthDescription()
}
