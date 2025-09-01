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
            Text("ConnectAppleHealth".localized)
                .customFont(style: TypographyStyle.h3Bold)
                .multilineTextAlignment(.center)

            Text("AppleHealthAccessInfo".localized)
                .foregroundColor(Color.black.opacity(0.56))
                .customFont(style: TypographyStyle.bodyLRegular)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }
}

#Preview {
    AppleHealthDescription()
}
