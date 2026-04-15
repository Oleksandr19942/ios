//
//  AnimatedActionButton.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 07.01.2026.
//

import SwiftUI

struct AnimatedActionButton: View {
    private enum Metrics {
        static let imageSide: CGFloat = 18
        static let tapSide: CGFloat = 20
    }

    let defaultImage: String
    let temporaryImage: String
    let action: () -> Void

    @State private var isAnimating = false

    var body: some View {
        Button {
            Haptic.light()
            triggerAnimation()
            action()
        } label: {
            ZStack {
                Circle()
                    .fill(Color.background)
                    .frame(width: Metrics.imageSide, height: Metrics.imageSide)
                    .scaleEffect(isAnimating ? 1 : 0.1)
                    .opacity(isAnimating ? 1 : 0)
                    .animation(.easeOut(duration: 0.2), value: isAnimating)

                Image(isAnimating ? temporaryImage : defaultImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Metrics.imageSide, height: Metrics.imageSide)
                    .transition(.scale.combined(with: .opacity))
            }
            .frame(width: Metrics.tapSide, height: Metrics.tapSide)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func triggerAnimation() {
        guard !isAnimating else { return }

        withAnimation {
            isAnimating = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                isAnimating = false
            }
        }
    }
}

#Preview {
    AnimatedActionButton(defaultImage: "heart", temporaryImage: "heart.fill", action: { })
}
