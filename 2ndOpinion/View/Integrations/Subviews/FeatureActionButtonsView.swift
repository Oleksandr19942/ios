//
//  FeatureActionButtonsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct FeatureActionButtonsView: View {
    var primaryTitle: String
    var secondaryTitle: String
    var onPrimaryAction: () -> Void
    var onSecondaryAction: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onPrimaryAction) {
                Text(primaryTitle)
                    .customFont(style: .buttonL)
                    .frame(maxWidth: .infinity, maxHeight: 44)
                    .background(Color("blue43"))
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }

            Button(action: onSecondaryAction) {
                Text(secondaryTitle)
                    .foregroundColor(.black)
                    .customFont(style: .buttonL)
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
    FeatureActionButtonsView(
           primaryTitle: "Connect Apple Health",
           secondaryTitle: "Skip for now",
           onPrimaryAction: {},
           onSecondaryAction: {}
       )
}
