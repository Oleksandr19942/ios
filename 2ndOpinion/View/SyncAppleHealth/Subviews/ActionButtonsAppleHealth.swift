//
//  ActionButtonsAppleHealth.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct ActionButtonsAppleHealth: View {
    var onSync: () -> Void
    var onSkip: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onSync) {
                Text("connect_apple_health".localized)
                    .customFont(style: TypographyStyle.buttonL)
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(Color("blue43"))
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            Button(action: onSkip) {
                Text("SkipForNow".localized)
                    .foregroundColor(.black)
                    .customFont(style: TypographyStyle.buttonL)
                    .frame(maxWidth: .infinity, maxHeight: 44)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.grey224), lineWidth: 1)
            )
        }
        .padding(.horizontal, 8)
    }
}

#Preview {
    ActionButtonsAppleHealth(onSync: {}, onSkip: {})
}
