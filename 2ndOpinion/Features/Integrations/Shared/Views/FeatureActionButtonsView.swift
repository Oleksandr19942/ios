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
    var isPrimaryEnabled: Bool = true
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull, style: .continuous)
    }
    
    var body: some View {
        Button(action: onPrimaryAction) {
            HStack(alignment: .center, spacing: 0) {
                Text(primaryTitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(0)
            .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .center)
            .background(shape.fill(Color("blue43")))
        }
        .padding(.bottom, 8)
        .buttonStyle(
            InteractiveGlassStyle(
                shape: shape,
                tintOpacity: 1,
                scale: 1.02,
                width: nil,
                height: nil
            )
        )
        .disabled(!isPrimaryEnabled)
    }
}

#Preview {
    VStack(spacing: 24) {
        FeatureActionButtonsView(
            primaryTitle: "Connect Apple Health",
            secondaryTitle: "Skip for now",
            onPrimaryAction: {}
        )
        FeatureActionButtonsView(
            primaryTitle: "Share Location",
            onPrimaryAction: {}
        )
    }
}
