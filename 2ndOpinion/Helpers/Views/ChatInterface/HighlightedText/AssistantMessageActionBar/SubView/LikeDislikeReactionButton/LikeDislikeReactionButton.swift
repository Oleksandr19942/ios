//
//  LikeDislikeReactionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//


import SwiftUI

struct LikeDislikeReactionButton: View {
    private enum Metrics {
        static let imageSide: CGFloat = 20
        static let tapSide: CGFloat = 28
    }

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
                .frame(width: Metrics.imageSide, height: Metrics.imageSide)
                .frame(width: Metrics.tapSide, height: Metrics.tapSide)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    LikeDislikeReactionButton(image: "heart.fill", action: { })
}
