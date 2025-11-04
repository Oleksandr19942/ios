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
            HStack {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                Text(title.localized)
                    .foregroundColor(.black)
                    .customFont(style: .buttonL)
                    .padding(.leading)
            }
            .frame(maxWidth: .infinity, maxHeight: 44)
            .background(.white)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.grey224), lineWidth: 1)
        )
    }
}