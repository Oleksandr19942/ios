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
    let action: (AuthType) -> Void

    var body: some View {
        Button(action: {
            action(authType)
        }) {
            HStack(alignment: .center, spacing: 0) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                
                Text(title.localized)
                    .foregroundColor(.black)
                    .font(.system(size: 16, weight: .medium, design: .default))
                    .padding(.leading)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .center)
            .background(Constants.SurfaceSurfacePrimary)
            .cornerRadius(Constants.RadiusRadiusFull)
        }
        .overlay(
            RoundedRectangle(cornerRadius: Constants.RadiusRadiusFull)
                .inset(by: 0.5)
                .stroke(Color(red: 0.04, green: 0.04, blue: 0.04).opacity(0.08), lineWidth: 1)
        )
    }
}