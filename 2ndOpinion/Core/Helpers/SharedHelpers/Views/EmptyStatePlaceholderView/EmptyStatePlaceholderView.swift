//
//  EmptyStatePlaceholderView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 12.07.2025.
//

import SwiftUI

struct EmptyStatePlaceholderView: View {
    let imageName: String
    let title: String
    let subtitle: String
    let buttonTitle: String?
    let onAdd: (() -> Void)?
    
    private var buttonShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull, style: .continuous)
    }
    
    private let buttonHeight: CGFloat = 44
    
    private var bottomPadding: CGFloat {
        buttonTitle == nil || onAdd == nil
            ? 132 + buttonHeight
            : 132
    }
    
    var body: some View {
        VStack() {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 132, height: 132)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Constants.ForegroundForegroundPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.system(size: 17, weight: .regular))
                    .multilineTextAlignment(.center)
                    .lineSpacing(0.5)
                    .foregroundColor(Constants.ForegroundForegroundSecondary)
                    .padding(.horizontal, 28)
            }
            
            if let buttonTitle, let onAdd {
                Button(action: {
                    withAnimation {
                        onAdd()
                    }
                }) {
                    Text(buttonTitle)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 18)
                        .background(buttonShape.fill(Color.blue43))
                        .clipShape(buttonShape)
                }
                .buttonStyle(
                    InteractiveGlassStyle(
                        shape: buttonShape,
                        tintOpacity: 1,
                        scale: 1.02,
                        width: nil,
                        height: nil
                    )
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 132/*bottomPadding*/)
    }
}
