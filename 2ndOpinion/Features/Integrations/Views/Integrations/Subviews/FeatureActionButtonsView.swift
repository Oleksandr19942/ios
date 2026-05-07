//
//  FeatureActionButtonsView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 30.07.2025.
//

import SwiftUI

struct FeatureActionButtonsView: View {
    var primaryTitle: String
    var secondaryTitle: String?
    var onPrimaryAction: () -> Void
    var onSecondaryAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onPrimaryAction) {
                HStack(alignment: .center, spacing: 0) {
                    Text(primaryTitle)
                        .customFont(style: .buttonL)
                        .foregroundColor(.white)
                }
                .padding(0)
                .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .center)
                .background(Color("blue43"))
                .cornerRadius(Constants.RadiusRadiusFull)
            }

            if let secondaryTitle, let onSecondaryAction {
                Button(action: onSecondaryAction) {
                    HStack(alignment: .center, spacing: 0) {
                        Text(secondaryTitle)
                            .foregroundColor(.black)
                            .customFont(style: .buttonL)
                    }
                    .padding(0)
                    .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .center)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull)
                        .stroke(Color(.grey224), lineWidth: 1)
                )
                .cornerRadius(Constants.RadiusRadiusFull)
            }
        }
        .padding(.bottom, 8)
    }
}

#Preview {
    VStack(spacing: 24) {
        FeatureActionButtonsView(
            primaryTitle: "Connect Apple Health",
            secondaryTitle: "Skip for now",
            onPrimaryAction: {},
            onSecondaryAction: {}
        )
        FeatureActionButtonsView(
            primaryTitle: "Share Location",
            onPrimaryAction: {}
        )
    }
}
