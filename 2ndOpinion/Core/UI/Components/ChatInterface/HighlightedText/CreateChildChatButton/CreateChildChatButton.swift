//
//  CreateChildChatButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 22.12.2025.
//

import SwiftUI

struct CreateChildChatButton: View {
    let title: String
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 36)
                .customFont(style: .bodyLMediumTight)
                .background(shape.fill(.blue43))
                .multilineTextAlignment(.center)
        }
        .buttonStyle(
            InteractiveGlassStyle(
                shape: shape,
                tintOpacity: 1,
                scale: 1.02,
                width: nil,
                height: nil
            )
        )
        .padding(.leading)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }
}

#Preview {
    CreateChildChatButton(title: "Test", action: {})
}
