//
//  AuthButtonView.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 04.11.2025.
//


import SwiftUI

struct AuthButtonView: View {
    let imageName: String
    let title: String
    let authType: AuthType
    let backgroundColor: Color
    let titleColor: Color
    let action: (AuthType) -> Void
    
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull, style: .continuous)
    }

    init(
        imageName: String,
        title: String,
        authType: AuthType,
        backgroundColor: Color = Constants.SurfaceSurfacePrimary,
        titleColor: Color = .black,
        action: @escaping (AuthType) -> Void
    ) {
        self.imageName = imageName
        self.title = title
        self.authType = authType
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor
        self.action = action
    }

    var body: some View {
        Button(action: {
            action(authType)
        }) {
            HStack(alignment: .center, spacing: 0) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                
                Text(title.localized)
                    .foregroundColor(titleColor)
                    .font(.system(size: 16, weight: .medium, design: .default))
                    .padding(.leading)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(
                shape.fill(backgroundColor)
            )
        }
        .buttonStyle(
            InteractiveGlassStyle(
                shape: shape,
                tintOpacity: 1,
                scale: 1.3,
                width: nil,
                height: nil
            )
        )
        .shadow(color: .black.opacity(0.12), radius: 40, x: 0, y: 8)
    }
}
