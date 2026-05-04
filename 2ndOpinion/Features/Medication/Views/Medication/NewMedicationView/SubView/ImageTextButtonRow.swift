//
//  ImageTextButtonRow.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 14.07.2025.
//

import SwiftUI

struct ImageTextButtonRow: View {
    let text: String
    let imageName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 24)

                Text(text)
                    .customFont(style: TypographyStyle.bodyLRegular)
                    .foregroundColor(.primary)
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .background(Color.white)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .padding(.horizontal, 16)
    }
}

#Preview {
    ImageTextButtonRow(text: "Test", imageName: "scan", action: {})
}
