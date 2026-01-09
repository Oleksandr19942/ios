//
//  LikeDislikeReactionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//


import SwiftUI

struct LikeDislikeReactionButton: View {
    let image: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.light()
            action()
        } label: {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    LikeDislikeReactionButton(image: "heart.fill", action: { })
}
